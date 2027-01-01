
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
                },"alerta": {
                  Row: {
                    "adiado_ate": string | null,"chave_dedup": string,"created_at": string,"created_by": string | null,"dados": NonNullable<Json>,"entidade_id": string,"entidade_tipo": string,"id": string,"mensagem": string,"motivo_adiamento": string | null,"ocorrencia_id": string | null,"processo_id": string | null,"reconhecido_em": string | null,"reconhecido_por": string | null,"regra_id": string,"renovado_em": string | null,"resolucao": string | null,"resolvido_em": string | null,"responsavel_id": string | null,"severidade": string,"status": string,"tenant_id": string,"titulo": string,"updated_at": string,"updated_by": string | null,"vence_em": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "adiado_ate"?: string | null,"chave_dedup": string,"created_at"?: string,"created_by"?: string | null,"dados"?: NonNullable<Json>,"entidade_id": string,"entidade_tipo": string,"id"?: string,"mensagem": string,"motivo_adiamento"?: string | null,"ocorrencia_id"?: string | null,"processo_id"?: string | null,"reconhecido_em"?: string | null,"reconhecido_por"?: string | null,"regra_id": string,"renovado_em"?: string | null,"resolucao"?: string | null,"resolvido_em"?: string | null,"responsavel_id"?: string | null,"severidade": string,"status"?: string,"tenant_id": string,"titulo": string,"updated_at"?: string,"updated_by"?: string | null,"vence_em"?: string | null
                  }
                  Update: {
                    "adiado_ate"?: string | null,"chave_dedup"?: string,"created_at"?: string,"created_by"?: string | null,"dados"?: NonNullable<Json>,"entidade_id"?: string,"entidade_tipo"?: string,"id"?: string,"mensagem"?: string,"motivo_adiamento"?: string | null,"ocorrencia_id"?: string | null,"processo_id"?: string | null,"reconhecido_em"?: string | null,"reconhecido_por"?: string | null,"regra_id"?: string,"renovado_em"?: string | null,"resolucao"?: string | null,"resolvido_em"?: string | null,"responsavel_id"?: string | null,"severidade"?: string,"status"?: string,"tenant_id"?: string,"titulo"?: string,"updated_at"?: string,"updated_by"?: string | null,"vence_em"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "alerta_ocorrencia_id_fkey"
      columns: ["ocorrencia_id"]
isOneToOne: false
      referencedRelation: "ocorrencia"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "alerta_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "alerta_regra_id_fkey"
      columns: ["regra_id"]
isOneToOne: false
      referencedRelation: "regra_alerta"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "alerta_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"amostra": {
                  Row: {
                    "avaliacao": NonNullable<Json>,"avaliacao_md": string | null,"avaliada_em": string | null,"avaliada_por": string | null,"cancelado_em": string | null,"cancelado_por": string | null,"codigo": string,"codigo_rastreio": string | null,"cotacao_id": string | null,"courier_parceiro_id": string | null,"created_at": string,"created_by": string | null,"custo": number | null,"custo_frete": number | null,"enviada_em": string | null,"fornecedor_id": string,"guardada_em": string | null,"id": string,"lacrada_e_assinada": boolean,"moeda_id": string | null,"motivo_cancelamento": string | null,"processo_id": string | null,"produto_id": string | null,"quantidade": number,"recebida_em": string | null,"reembolsavel": boolean | null,"resultado": string,"rfq_id": string | null,"solicitada_em": string,"status": string,"tenant_id": string,"tipo": string,"tributos_pagos_brl": number | null,"updated_at": string,"updated_by": string | null,"valor_declarado_usd": number | null
                  }
                  ComputedFields: never
                  Insert: {
                    "avaliacao"?: NonNullable<Json>,"avaliacao_md"?: string | null,"avaliada_em"?: string | null,"avaliada_por"?: string | null,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"codigo": string,"codigo_rastreio"?: string | null,"cotacao_id"?: string | null,"courier_parceiro_id"?: string | null,"created_at"?: string,"created_by"?: string | null,"custo"?: number | null,"custo_frete"?: number | null,"enviada_em"?: string | null,"fornecedor_id": string,"guardada_em"?: string | null,"id"?: string,"lacrada_e_assinada"?: boolean,"moeda_id"?: string | null,"motivo_cancelamento"?: string | null,"processo_id"?: string | null,"produto_id"?: string | null,"quantidade"?: number,"recebida_em"?: string | null,"reembolsavel"?: boolean | null,"resultado"?: string,"rfq_id"?: string | null,"solicitada_em": string,"status"?: string,"tenant_id": string,"tipo": string,"tributos_pagos_brl"?: number | null,"updated_at"?: string,"updated_by"?: string | null,"valor_declarado_usd"?: number | null
                  }
                  Update: {
                    "avaliacao"?: NonNullable<Json>,"avaliacao_md"?: string | null,"avaliada_em"?: string | null,"avaliada_por"?: string | null,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"codigo"?: string,"codigo_rastreio"?: string | null,"cotacao_id"?: string | null,"courier_parceiro_id"?: string | null,"created_at"?: string,"created_by"?: string | null,"custo"?: number | null,"custo_frete"?: number | null,"enviada_em"?: string | null,"fornecedor_id"?: string,"guardada_em"?: string | null,"id"?: string,"lacrada_e_assinada"?: boolean,"moeda_id"?: string | null,"motivo_cancelamento"?: string | null,"processo_id"?: string | null,"produto_id"?: string | null,"quantidade"?: number,"recebida_em"?: string | null,"reembolsavel"?: boolean | null,"resultado"?: string,"rfq_id"?: string | null,"solicitada_em"?: string,"status"?: string,"tenant_id"?: string,"tipo"?: string,"tributos_pagos_brl"?: number | null,"updated_at"?: string,"updated_by"?: string | null,"valor_declarado_usd"?: number | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "amostra_cotacao_id_fkey"
      columns: ["cotacao_id"]
isOneToOne: false
      referencedRelation: "cotacao_fornecedor"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "amostra_courier_parceiro_id_fkey"
      columns: ["courier_parceiro_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "amostra_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "amostra_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "amostra_moeda_id_fkey"
      columns: ["moeda_id"]
isOneToOne: false
      referencedRelation: "moeda"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "amostra_produto_id_fkey"
      columns: ["produto_id"]
isOneToOne: false
      referencedRelation: "produto"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "amostra_rfq_id_fkey"
      columns: ["rfq_id"]
isOneToOne: false
      referencedRelation: "rfq"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "amostra_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fk_amostra_processo_id"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    }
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
                },"assistente_consulta": {
                  Row: {
                    "avaliacao": number | null,"contexto_id": string | null,"contexto_tipo": string | null,"created_at": string,"created_by": string | null,"custo_usd": number | null,"fontes": NonNullable<Json>,"id": string,"modelo": string | null,"pergunta": string,"resposta_md": string | null,"tenant_id": string,"tokens_entrada": number | null,"tokens_saida": number | null,"updated_at": string,"updated_by": string | null,"usuario_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "avaliacao"?: number | null,"contexto_id"?: string | null,"contexto_tipo"?: string | null,"created_at"?: string,"created_by"?: string | null,"custo_usd"?: number | null,"fontes"?: NonNullable<Json>,"id"?: string,"modelo"?: string | null,"pergunta": string,"resposta_md"?: string | null,"tenant_id": string,"tokens_entrada"?: number | null,"tokens_saida"?: number | null,"updated_at"?: string,"updated_by"?: string | null,"usuario_id": string
                  }
                  Update: {
                    "avaliacao"?: number | null,"contexto_id"?: string | null,"contexto_tipo"?: string | null,"created_at"?: string,"created_by"?: string | null,"custo_usd"?: number | null,"fontes"?: NonNullable<Json>,"id"?: string,"modelo"?: string | null,"pergunta"?: string,"resposta_md"?: string | null,"tenant_id"?: string,"tokens_entrada"?: number | null,"tokens_saida"?: number | null,"updated_at"?: string,"updated_by"?: string | null,"usuario_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "assistente_consulta_tenant_id_fkey"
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
                },"beneficio_fiscal_uf": {
                  Row: {
                    "aliquota_destacada_interna_pct": number | null,"antecipacao_pct": number | null,"ativo": boolean,"base_legal": string | null,"carga_efetiva_interestadual_pct": number | null,"carga_efetiva_interna_pct": number | null,"codigo": string,"conferido_em": string | null,"created_at": string,"created_by": string | null,"exige_garantia": boolean | null,"fonte_url": string | null,"id": string,"nome": string,"publico": string,"requisitos_md": string | null,"riscos_md": string | null,"taxa_fundo_pct": number | null,"tipo": string,"uf_id": string,"updated_at": string,"updated_by": string | null,"vigencia_fim": string | null,"vigencia_inicio": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "aliquota_destacada_interna_pct"?: number | null,"antecipacao_pct"?: number | null,"ativo"?: boolean,"base_legal"?: string | null,"carga_efetiva_interestadual_pct"?: number | null,"carga_efetiva_interna_pct"?: number | null,"codigo": string,"conferido_em"?: string | null,"created_at"?: string,"created_by"?: string | null,"exige_garantia"?: boolean | null,"fonte_url"?: string | null,"id"?: string,"nome": string,"publico": string,"requisitos_md"?: string | null,"riscos_md"?: string | null,"taxa_fundo_pct"?: number | null,"tipo": string,"uf_id": string,"updated_at"?: string,"updated_by"?: string | null,"vigencia_fim"?: string | null,"vigencia_inicio"?: string | null
                  }
                  Update: {
                    "aliquota_destacada_interna_pct"?: number | null,"antecipacao_pct"?: number | null,"ativo"?: boolean,"base_legal"?: string | null,"carga_efetiva_interestadual_pct"?: number | null,"carga_efetiva_interna_pct"?: number | null,"codigo"?: string,"conferido_em"?: string | null,"created_at"?: string,"created_by"?: string | null,"exige_garantia"?: boolean | null,"fonte_url"?: string | null,"id"?: string,"nome"?: string,"publico"?: string,"requisitos_md"?: string | null,"riscos_md"?: string | null,"taxa_fundo_pct"?: number | null,"tipo"?: string,"uf_id"?: string,"updated_at"?: string,"updated_by"?: string | null,"vigencia_fim"?: string | null,"vigencia_inicio"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_beneficio_fiscal_uf"
      columns: ["uf_id"]
isOneToOne: false
      referencedRelation: "uf"
      referencedColumns: ["id"]
    }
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
                },"classificacao_fiscal_parecer": {
                  Row: {
                    "anexo_id": string | null,"consulta_formal_numero": string | null,"created_at": string,"created_by": string | null,"fundamento_md": string,"id": string,"ncm_alternativas": (string)[],"ncm_id": string,"produto_id": string,"risco": string | null,"tenant_id": string,"updated_at": string,"updated_by": string | null,"validado_em": string | null,"validado_por_parceiro_id": string | null,"vigente": boolean
                  }
                  ComputedFields: never
                  Insert: {
                    "anexo_id"?: string | null,"consulta_formal_numero"?: string | null,"created_at"?: string,"created_by"?: string | null,"fundamento_md": string,"id"?: string,"ncm_alternativas"?: (string)[],"ncm_id": string,"produto_id": string,"risco"?: string | null,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null,"validado_em"?: string | null,"validado_por_parceiro_id"?: string | null,"vigente"?: boolean
                  }
                  Update: {
                    "anexo_id"?: string | null,"consulta_formal_numero"?: string | null,"created_at"?: string,"created_by"?: string | null,"fundamento_md"?: string,"id"?: string,"ncm_alternativas"?: (string)[],"ncm_id"?: string,"produto_id"?: string,"risco"?: string | null,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null,"validado_em"?: string | null,"validado_por_parceiro_id"?: string | null,"vigente"?: boolean
                  }
                  Relationships: [
                    {
      foreignKeyName: "classificacao_fiscal_parecer_anexo_id_fkey"
      columns: ["anexo_id"]
isOneToOne: false
      referencedRelation: "anexo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "classificacao_fiscal_parecer_ncm_id_fkey"
      columns: ["ncm_id"]
isOneToOne: false
      referencedRelation: "ncm"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "classificacao_fiscal_parecer_produto_id_fkey"
      columns: ["produto_id"]
isOneToOne: false
      referencedRelation: "produto"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "classificacao_fiscal_parecer_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "classificacao_fiscal_parecer_validado_por_parceiro_id_fkey"
      columns: ["validado_por_parceiro_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    }
                  ]
                },"cobertura_fonte": {
                  Row: {
                    "calculada_em": string,"cobre_aereo": boolean | null,"created_at": string,"created_by": string | null,"data_corte": string | null,"fonte_id": string,"fornecedores_distintos": number | null,"id": string,"importador_id": string | null,"pct_com_exportador": number | null,"pct_com_ncm8": number | null,"pct_com_valor": number | null,"periodo_fim": string | null,"periodo_inicio": string | null,"registros": number,"tenant_id": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "calculada_em"?: string,"cobre_aereo"?: boolean | null,"created_at"?: string,"created_by"?: string | null,"data_corte"?: string | null,"fonte_id": string,"fornecedores_distintos"?: number | null,"id"?: string,"importador_id"?: string | null,"pct_com_exportador"?: number | null,"pct_com_ncm8"?: number | null,"pct_com_valor"?: number | null,"periodo_fim"?: string | null,"periodo_inicio"?: string | null,"registros"?: number,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "calculada_em"?: string,"cobre_aereo"?: boolean | null,"created_at"?: string,"created_by"?: string | null,"data_corte"?: string | null,"fonte_id"?: string,"fornecedores_distintos"?: number | null,"id"?: string,"importador_id"?: string | null,"pct_com_exportador"?: number | null,"pct_com_ncm8"?: number | null,"pct_com_valor"?: number | null,"periodo_fim"?: string | null,"periodo_inicio"?: string | null,"registros"?: number,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "cobertura_fonte_fonte_id_fkey"
      columns: ["fonte_id"]
isOneToOne: false
      referencedRelation: "fonte_dados"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "cobertura_fonte_importador_id_fkey"
      columns: ["importador_id"]
isOneToOne: false
      referencedRelation: "importador_nacional"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "cobertura_fonte_importador_id_fkey"
      columns: ["importador_id"]
isOneToOne: false
      referencedRelation: "vw_importador_resumo"
      referencedColumns: ["importador_id"]
    },{
      foreignKeyName: "cobertura_fonte_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"codigo_sequencia": {
                  Row: {
                    "ano": number | null,"id": string,"prefixo": string,"tenant_id": string | null,"ultimo": number
                  }
                  ComputedFields: never
                  Insert: {
                    "ano"?: number | null,"id"?: string,"prefixo": string,"tenant_id"?: string | null,"ultimo"?: number
                  }
                  Update: {
                    "ano"?: number | null,"id"?: string,"prefixo"?: string,"tenant_id"?: string | null,"ultimo"?: number
                  }
                  Relationships: [
                    {
      foreignKeyName: "codigo_sequencia_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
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
                },"conferencia_cruzada": {
                  Row: {
                    "campo": string,"confere": boolean,"created_at": string,"created_by": string | null,"executada_em": string,"executada_por": string | null,"gravidade": string | null,"id": string,"item_ref": string | null,"processo_id": string,"resolucao": string | null,"resolvido": boolean,"tenant_id": string,"tolerancia_aplicada": string | null,"updated_at": string,"updated_by": string | null,"valor_bl": string | null,"valor_declaracao": string | null,"valor_invoice": string | null,"valor_packing": string | null,"valor_pago": string | null,"valor_pedido": string | null,"valor_proforma": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "campo": string,"confere": boolean,"created_at"?: string,"created_by"?: string | null,"executada_em"?: string,"executada_por"?: string | null,"gravidade"?: string | null,"id"?: string,"item_ref"?: string | null,"processo_id": string,"resolucao"?: string | null,"resolvido"?: boolean,"tenant_id": string,"tolerancia_aplicada"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"valor_bl"?: string | null,"valor_declaracao"?: string | null,"valor_invoice"?: string | null,"valor_packing"?: string | null,"valor_pago"?: string | null,"valor_pedido"?: string | null,"valor_proforma"?: string | null
                  }
                  Update: {
                    "campo"?: string,"confere"?: boolean,"created_at"?: string,"created_by"?: string | null,"executada_em"?: string,"executada_por"?: string | null,"gravidade"?: string | null,"id"?: string,"item_ref"?: string | null,"processo_id"?: string,"resolucao"?: string | null,"resolvido"?: boolean,"tenant_id"?: string,"tolerancia_aplicada"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"valor_bl"?: string | null,"valor_declaracao"?: string | null,"valor_invoice"?: string | null,"valor_packing"?: string | null,"valor_pago"?: string | null,"valor_pedido"?: string | null,"valor_proforma"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "conferencia_cruzada_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "conferencia_cruzada_tenant_id_fkey"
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
                },"conhecimento_artigo": {
                  Row: {
                    "aplica_modalidades": (string)[] | null,"busca": unknown,"categoria": string,"corpo_md": string,"created_at": string,"created_by": string | null,"etapa_codigo": string | null,"fontes": NonNullable<Json>,"id": string,"ordem": number | null,"publicado": boolean,"resumo": string | null,"revisado_em": string | null,"revisado_por": string | null,"slug": string,"tags": (string)[] | null,"tenant_id": string,"titulo": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "aplica_modalidades"?: (string)[] | null,"busca"?: unknown,"categoria": string,"corpo_md": string,"created_at"?: string,"created_by"?: string | null,"etapa_codigo"?: string | null,"fontes"?: NonNullable<Json>,"id"?: string,"ordem"?: number | null,"publicado"?: boolean,"resumo"?: string | null,"revisado_em"?: string | null,"revisado_por"?: string | null,"slug": string,"tags"?: (string)[] | null,"tenant_id": string,"titulo": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "aplica_modalidades"?: (string)[] | null,"busca"?: unknown,"categoria"?: string,"corpo_md"?: string,"created_at"?: string,"created_by"?: string | null,"etapa_codigo"?: string | null,"fontes"?: NonNullable<Json>,"id"?: string,"ordem"?: number | null,"publicado"?: boolean,"resumo"?: string | null,"revisado_em"?: string | null,"revisado_por"?: string | null,"slug"?: string,"tags"?: (string)[] | null,"tenant_id"?: string,"titulo"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "conhecimento_artigo_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"conteiner": {
                  Row: {
                    "avariado": boolean,"created_at": string,"created_by": string | null,"data_descarga": string | null,"data_devolucao_vazio": string | null,"data_entrega": string | null,"data_saida_terminal": string | null,"dias_excedidos": number | null,"embarque_id": string,"free_time_fim": string | null,"id": string,"lacre": string | null,"numero": string,"peso_bruto_kg": number | null,"status": string,"tarifa_dia": number | null,"tarifa_moeda_id": string | null,"tenant_id": string,"tipo_conteiner_id": string,"updated_at": string,"updated_by": string | null,"vgm_kg": number | null,"volumes": number | null
                  }
                  ComputedFields: never
                  Insert: {
                    "avariado"?: boolean,"created_at"?: string,"created_by"?: string | null,"data_descarga"?: string | null,"data_devolucao_vazio"?: string | null,"data_entrega"?: string | null,"data_saida_terminal"?: string | null,"dias_excedidos"?: number | null,"embarque_id": string,"free_time_fim"?: string | null,"id"?: string,"lacre"?: string | null,"numero": string,"peso_bruto_kg"?: number | null,"status"?: string,"tarifa_dia"?: number | null,"tarifa_moeda_id"?: string | null,"tenant_id": string,"tipo_conteiner_id": string,"updated_at"?: string,"updated_by"?: string | null,"vgm_kg"?: number | null,"volumes"?: number | null
                  }
                  Update: {
                    "avariado"?: boolean,"created_at"?: string,"created_by"?: string | null,"data_descarga"?: string | null,"data_devolucao_vazio"?: string | null,"data_entrega"?: string | null,"data_saida_terminal"?: string | null,"dias_excedidos"?: number | null,"embarque_id"?: string,"free_time_fim"?: string | null,"id"?: string,"lacre"?: string | null,"numero"?: string,"peso_bruto_kg"?: number | null,"status"?: string,"tarifa_dia"?: number | null,"tarifa_moeda_id"?: string | null,"tenant_id"?: string,"tipo_conteiner_id"?: string,"updated_at"?: string,"updated_by"?: string | null,"vgm_kg"?: number | null,"volumes"?: number | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "conteiner_embarque_id_fkey"
      columns: ["embarque_id"]
isOneToOne: false
      referencedRelation: "embarque"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "conteiner_tarifa_moeda_id_fkey"
      columns: ["tarifa_moeda_id"]
isOneToOne: false
      referencedRelation: "moeda"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "conteiner_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "conteiner_tipo_conteiner_id_fkey"
      columns: ["tipo_conteiner_id"]
isOneToOne: false
      referencedRelation: "tipo_conteiner"
      referencedColumns: ["id"]
    }
                  ]
                },"contrato_cambio": {
                  Row: {
                    "codigo": string,"contrato_anexo_id": string | null,"data_contratacao": string,"data_liquidacao": string | null,"empresa_id": string,"id": string,"instituicao_id": string,"iof_brl": number | null,"modalidade": string,"moeda_id": string,"natureza": string | null,"numero": string | null,"ptax_do_dia": number | null,"saldo_a_vincular": number | null,"spread_pct": number | null,"status": string,"swift_anexo_id": string | null,"tarifas_brl": number | null,"taxa": number,"tenant_id": string,"tipo": string,"valor_brl": number | null,"valor_moeda": number,"vet": number | null
                  }
                  ComputedFields: never
                  Insert: {
                    "codigo": string,"contrato_anexo_id"?: string | null,"data_contratacao": string,"data_liquidacao"?: string | null,"empresa_id": string,"id"?: string,"instituicao_id": string,"iof_brl"?: number | null,"modalidade": string,"moeda_id": string,"natureza"?: string | null,"numero"?: string | null,"ptax_do_dia"?: number | null,"saldo_a_vincular"?: number | null,"spread_pct"?: never,"status"?: string,"swift_anexo_id"?: string | null,"tarifas_brl"?: number | null,"taxa": number,"tenant_id": string,"tipo"?: string,"valor_brl"?: never,"valor_moeda": number,"vet"?: never
                  }
                  Update: {
                    "codigo"?: string,"contrato_anexo_id"?: string | null,"data_contratacao"?: string,"data_liquidacao"?: string | null,"empresa_id"?: string,"id"?: string,"instituicao_id"?: string,"iof_brl"?: number | null,"modalidade"?: string,"moeda_id"?: string,"natureza"?: string | null,"numero"?: string | null,"ptax_do_dia"?: number | null,"saldo_a_vincular"?: number | null,"spread_pct"?: never,"status"?: string,"swift_anexo_id"?: string | null,"tarifas_brl"?: number | null,"taxa"?: number,"tenant_id"?: string,"tipo"?: string,"valor_brl"?: never,"valor_moeda"?: number,"vet"?: never
                  }
                  Relationships: [
                    {
      foreignKeyName: "contrato_cambio_contrato_anexo_id_fkey"
      columns: ["contrato_anexo_id"]
isOneToOne: false
      referencedRelation: "anexo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "contrato_cambio_empresa_id_fkey"
      columns: ["empresa_id"]
isOneToOne: false
      referencedRelation: "empresa"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "contrato_cambio_instituicao_id_fkey"
      columns: ["instituicao_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "contrato_cambio_moeda_id_fkey"
      columns: ["moeda_id"]
isOneToOne: false
      referencedRelation: "moeda"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "contrato_cambio_swift_anexo_id_fkey"
      columns: ["swift_anexo_id"]
isOneToOne: false
      referencedRelation: "anexo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "contrato_cambio_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"contrato_cambio_vinculo": {
                  Row: {
                    "contrato_id": string,"id": string,"pagamento_id": string,"tenant_id": string,"valor_moeda": number
                  }
                  ComputedFields: never
                  Insert: {
                    "contrato_id": string,"id"?: string,"pagamento_id": string,"tenant_id": string,"valor_moeda": number
                  }
                  Update: {
                    "contrato_id"?: string,"id"?: string,"pagamento_id"?: string,"tenant_id"?: string,"valor_moeda"?: number
                  }
                  Relationships: [
                    {
      foreignKeyName: "contrato_cambio_vinculo_contrato_id_fkey"
      columns: ["contrato_id"]
isOneToOne: false
      referencedRelation: "contrato_cambio"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "contrato_cambio_vinculo_pagamento_id_fkey"
      columns: ["pagamento_id"]
isOneToOne: false
      referencedRelation: "pagamento_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "contrato_cambio_vinculo_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"contrato_fornecedor": {
                  Row: {
                    "anexo_id": string | null,"assinado_em": string | null,"assinado_por": string | null,"cancelado_em": string | null,"cancelado_por": string | null,"clausulas_md": string | null,"created_at": string,"created_by": string | null,"fornecedor_id": string,"foro": string | null,"garantia_meses": number | null,"id": string,"idiomas": (string)[],"lei_aplicavel": string | null,"motivo_cancelamento": string | null,"multa_atraso_pct_dia": number | null,"multa_atraso_teto_pct": number | null,"numero": string | null,"tem_carimbo_empresa": boolean,"tenant_id": string,"tipo": string,"titulo": string,"tolerancia_quantidade_pct": number | null,"updated_at": string,"updated_by": string | null,"vigencia_fim": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "anexo_id"?: string | null,"assinado_em"?: string | null,"assinado_por"?: string | null,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"clausulas_md"?: string | null,"created_at"?: string,"created_by"?: string | null,"fornecedor_id": string,"foro"?: string | null,"garantia_meses"?: number | null,"id"?: string,"idiomas"?: (string)[],"lei_aplicavel"?: string | null,"motivo_cancelamento"?: string | null,"multa_atraso_pct_dia"?: number | null,"multa_atraso_teto_pct"?: number | null,"numero"?: string | null,"tem_carimbo_empresa"?: boolean,"tenant_id": string,"tipo": string,"titulo": string,"tolerancia_quantidade_pct"?: number | null,"updated_at"?: string,"updated_by"?: string | null,"vigencia_fim"?: string | null
                  }
                  Update: {
                    "anexo_id"?: string | null,"assinado_em"?: string | null,"assinado_por"?: string | null,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"clausulas_md"?: string | null,"created_at"?: string,"created_by"?: string | null,"fornecedor_id"?: string,"foro"?: string | null,"garantia_meses"?: number | null,"id"?: string,"idiomas"?: (string)[],"lei_aplicavel"?: string | null,"motivo_cancelamento"?: string | null,"multa_atraso_pct_dia"?: number | null,"multa_atraso_teto_pct"?: number | null,"numero"?: string | null,"tem_carimbo_empresa"?: boolean,"tenant_id"?: string,"tipo"?: string,"titulo"?: string,"tolerancia_quantidade_pct"?: number | null,"updated_at"?: string,"updated_by"?: string | null,"vigencia_fim"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "contrato_fornecedor_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "contrato_fornecedor_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "contrato_fornecedor_tenant_id_fkey"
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
                },"cotacao_cambio_instituicao": {
                  Row: {
                    "cotada_em": string,"escolhida": boolean,"id": string,"instituicao_id": string,"iof_brl": number | null,"moeda_id": string,"pagamento_id": string | null,"ptax_referencia": number | null,"tarifas_brl": number | null,"taxa_ofertada": number,"tenant_id": string,"valida_ate": string | null,"valor_moeda": number,"vet": number | null
                  }
                  ComputedFields: never
                  Insert: {
                    "cotada_em": string,"escolhida"?: boolean,"id"?: string,"instituicao_id": string,"iof_brl"?: number | null,"moeda_id": string,"pagamento_id"?: string | null,"ptax_referencia"?: number | null,"tarifas_brl"?: number | null,"taxa_ofertada": number,"tenant_id": string,"valida_ate"?: string | null,"valor_moeda": number,"vet"?: never
                  }
                  Update: {
                    "cotada_em"?: string,"escolhida"?: boolean,"id"?: string,"instituicao_id"?: string,"iof_brl"?: number | null,"moeda_id"?: string,"pagamento_id"?: string | null,"ptax_referencia"?: number | null,"tarifas_brl"?: number | null,"taxa_ofertada"?: number,"tenant_id"?: string,"valida_ate"?: string | null,"valor_moeda"?: number,"vet"?: never
                  }
                  Relationships: [
                    {
      foreignKeyName: "cotacao_cambio_instituicao_instituicao_id_fkey"
      columns: ["instituicao_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "cotacao_cambio_instituicao_moeda_id_fkey"
      columns: ["moeda_id"]
isOneToOne: false
      referencedRelation: "moeda"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "cotacao_cambio_instituicao_pagamento_id_fkey"
      columns: ["pagamento_id"]
isOneToOne: false
      referencedRelation: "pagamento_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "cotacao_cambio_instituicao_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"cotacao_fornecedor": {
                  Row: {
                    "amostra_reembolsavel": boolean | null,"anexo_id": string | null,"cancelado_em": string | null,"cancelado_por": string | null,"condicao_pagamento": string | null,"created_at": string,"created_by": string | null,"custo_amostra": number | null,"custo_molde": number | null,"fornecedor_id": string,"garantia_md": string | null,"id": string,"incoterm_id": string | null,"moeda_id": string,"motivo_cancelamento": string | null,"observacao_md": string | null,"origem_resposta": string,"pct_sinal": number | null,"pontuacao": number | null,"porto_embarque_id": string | null,"prazo_amostra_dias": number | null,"prazo_producao_dias": number | null,"recebida_em": string,"rfq_id": string,"status": string,"tenant_id": string,"updated_at": string,"updated_by": string | null,"valida_ate": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "amostra_reembolsavel"?: boolean | null,"anexo_id"?: string | null,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"condicao_pagamento"?: string | null,"created_at"?: string,"created_by"?: string | null,"custo_amostra"?: number | null,"custo_molde"?: number | null,"fornecedor_id": string,"garantia_md"?: string | null,"id"?: string,"incoterm_id"?: string | null,"moeda_id": string,"motivo_cancelamento"?: string | null,"observacao_md"?: string | null,"origem_resposta": string,"pct_sinal"?: number | null,"pontuacao"?: number | null,"porto_embarque_id"?: string | null,"prazo_amostra_dias"?: number | null,"prazo_producao_dias"?: number | null,"recebida_em": string,"rfq_id": string,"status"?: string,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null,"valida_ate"?: string | null
                  }
                  Update: {
                    "amostra_reembolsavel"?: boolean | null,"anexo_id"?: string | null,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"condicao_pagamento"?: string | null,"created_at"?: string,"created_by"?: string | null,"custo_amostra"?: number | null,"custo_molde"?: number | null,"fornecedor_id"?: string,"garantia_md"?: string | null,"id"?: string,"incoterm_id"?: string | null,"moeda_id"?: string,"motivo_cancelamento"?: string | null,"observacao_md"?: string | null,"origem_resposta"?: string,"pct_sinal"?: number | null,"pontuacao"?: number | null,"porto_embarque_id"?: string | null,"prazo_amostra_dias"?: number | null,"prazo_producao_dias"?: number | null,"recebida_em"?: string,"rfq_id"?: string,"status"?: string,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null,"valida_ate"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "cotacao_fornecedor_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "cotacao_fornecedor_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "cotacao_fornecedor_incoterm_id_fkey"
      columns: ["incoterm_id"]
isOneToOne: false
      referencedRelation: "incoterm"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "cotacao_fornecedor_moeda_id_fkey"
      columns: ["moeda_id"]
isOneToOne: false
      referencedRelation: "moeda"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "cotacao_fornecedor_porto_embarque_id_fkey"
      columns: ["porto_embarque_id"]
isOneToOne: false
      referencedRelation: "local_logistico"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "cotacao_fornecedor_rfq_id_fkey"
      columns: ["rfq_id"]
isOneToOne: false
      referencedRelation: "rfq"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "cotacao_fornecedor_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"cotacao_fornecedor_item": {
                  Row: {
                    "caixa_altura_cm": number | null,"caixa_comprimento_cm": number | null,"caixa_largura_cm": number | null,"caixa_peso_bruto_kg": number | null,"cancelado_em": string | null,"cancelado_por": string | null,"cotacao_id": string,"created_at": string,"created_by": string | null,"custo_nacionalizado_unit_brl": number | null,"desvio_especificacao_md": string | null,"id": string,"material_ofertado": string | null,"moq": number | null,"motivo_cancelamento": string | null,"preco_unitario": number,"quantidade": number,"rfq_item_id": string,"tenant_id": string,"unidades_por_caixa": number | null,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "caixa_altura_cm"?: number | null,"caixa_comprimento_cm"?: number | null,"caixa_largura_cm"?: number | null,"caixa_peso_bruto_kg"?: number | null,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"cotacao_id": string,"created_at"?: string,"created_by"?: string | null,"custo_nacionalizado_unit_brl"?: number | null,"desvio_especificacao_md"?: string | null,"id"?: string,"material_ofertado"?: string | null,"moq"?: number | null,"motivo_cancelamento"?: string | null,"preco_unitario": number,"quantidade": number,"rfq_item_id": string,"tenant_id": string,"unidades_por_caixa"?: number | null,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "caixa_altura_cm"?: number | null,"caixa_comprimento_cm"?: number | null,"caixa_largura_cm"?: number | null,"caixa_peso_bruto_kg"?: number | null,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"cotacao_id"?: string,"created_at"?: string,"created_by"?: string | null,"custo_nacionalizado_unit_brl"?: number | null,"desvio_especificacao_md"?: string | null,"id"?: string,"material_ofertado"?: string | null,"moq"?: number | null,"motivo_cancelamento"?: string | null,"preco_unitario"?: number,"quantidade"?: number,"rfq_item_id"?: string,"tenant_id"?: string,"unidades_por_caixa"?: number | null,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "cotacao_fornecedor_item_cotacao_id_fkey"
      columns: ["cotacao_id"]
isOneToOne: false
      referencedRelation: "cotacao_fornecedor"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "cotacao_fornecedor_item_rfq_item_id_fkey"
      columns: ["rfq_item_id"]
isOneToOne: false
      referencedRelation: "rfq_item"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "cotacao_fornecedor_item_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"cotacao_frete": {
                  Row: {
                    "anexo_id": string | null,"armador_id": string | null,"cbm": number | null,"codigo": string,"com_transbordo": boolean | null,"created_at": string,"created_by": string | null,"destino_id": string,"escolhida": boolean,"free_time_dias": number | null,"frete_pagamento": string | null,"frete_valor": number,"id": string,"inclui_seguro": boolean,"incoterm_id": string | null,"modal": string,"moeda_id": string,"motivo_escolha": string | null,"origem_id": string,"parceiro_id": string,"peso_kg": number | null,"processo_id": string | null,"quantidade_conteineres": number | null,"recebida_em": string,"servico": string | null,"simulacao_id": string | null,"taxas_destino": NonNullable<Json>,"taxas_origem": NonNullable<Json>,"tenant_id": string,"tipo_conteiner_id": string | null,"total_usd": number | null,"transit_time_dias": number | null,"updated_at": string,"updated_by": string | null,"valida_ate": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "anexo_id"?: string | null,"armador_id"?: string | null,"cbm"?: number | null,"codigo": string,"com_transbordo"?: boolean | null,"created_at"?: string,"created_by"?: string | null,"destino_id": string,"escolhida"?: boolean,"free_time_dias"?: number | null,"frete_pagamento"?: string | null,"frete_valor": number,"id"?: string,"inclui_seguro"?: boolean,"incoterm_id"?: string | null,"modal": string,"moeda_id": string,"motivo_escolha"?: string | null,"origem_id": string,"parceiro_id": string,"peso_kg"?: number | null,"processo_id"?: string | null,"quantidade_conteineres"?: number | null,"recebida_em": string,"servico"?: string | null,"simulacao_id"?: string | null,"taxas_destino"?: NonNullable<Json>,"taxas_origem"?: NonNullable<Json>,"tenant_id": string,"tipo_conteiner_id"?: string | null,"total_usd"?: number | null,"transit_time_dias"?: number | null,"updated_at"?: string,"updated_by"?: string | null,"valida_ate"?: string | null
                  }
                  Update: {
                    "anexo_id"?: string | null,"armador_id"?: string | null,"cbm"?: number | null,"codigo"?: string,"com_transbordo"?: boolean | null,"created_at"?: string,"created_by"?: string | null,"destino_id"?: string,"escolhida"?: boolean,"free_time_dias"?: number | null,"frete_pagamento"?: string | null,"frete_valor"?: number,"id"?: string,"inclui_seguro"?: boolean,"incoterm_id"?: string | null,"modal"?: string,"moeda_id"?: string,"motivo_escolha"?: string | null,"origem_id"?: string,"parceiro_id"?: string,"peso_kg"?: number | null,"processo_id"?: string | null,"quantidade_conteineres"?: number | null,"recebida_em"?: string,"servico"?: string | null,"simulacao_id"?: string | null,"taxas_destino"?: NonNullable<Json>,"taxas_origem"?: NonNullable<Json>,"tenant_id"?: string,"tipo_conteiner_id"?: string | null,"total_usd"?: number | null,"transit_time_dias"?: number | null,"updated_at"?: string,"updated_by"?: string | null,"valida_ate"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "cotacao_frete_anexo_id_fkey"
      columns: ["anexo_id"]
isOneToOne: false
      referencedRelation: "anexo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "cotacao_frete_armador_id_fkey"
      columns: ["armador_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "cotacao_frete_destino_id_fkey"
      columns: ["destino_id"]
isOneToOne: false
      referencedRelation: "local_logistico"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "cotacao_frete_incoterm_id_fkey"
      columns: ["incoterm_id"]
isOneToOne: false
      referencedRelation: "incoterm"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "cotacao_frete_moeda_id_fkey"
      columns: ["moeda_id"]
isOneToOne: false
      referencedRelation: "moeda"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "cotacao_frete_origem_id_fkey"
      columns: ["origem_id"]
isOneToOne: false
      referencedRelation: "local_logistico"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "cotacao_frete_parceiro_id_fkey"
      columns: ["parceiro_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "cotacao_frete_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "cotacao_frete_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "cotacao_frete_tipo_conteiner_id_fkey"
      columns: ["tipo_conteiner_id"]
isOneToOne: false
      referencedRelation: "tipo_conteiner"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fk_cotacao_frete_simulacao_id"
      columns: ["simulacao_id"]
isOneToOne: false
      referencedRelation: "simulacao_custo"
      referencedColumns: ["id"]
    }
                  ]
                },"cotacao_moeda": {
                  Row: {
                    "created_at": string,"created_by": string | null,"data": string,"fonte": string,"id": string,"moeda_id": string,"taxa_compra": number,"taxa_venda": number,"tipo_boletim": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"created_by"?: string | null,"data": string,"fonte"?: string,"id"?: string,"moeda_id": string,"taxa_compra": number,"taxa_venda": number,"tipo_boletim"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "created_at"?: string,"created_by"?: string | null,"data"?: string,"fonte"?: string,"id"?: string,"moeda_id"?: string,"taxa_compra"?: number,"taxa_venda"?: number,"tipo_boletim"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_cotacao_moeda_moeda"
      columns: ["moeda_id"]
isOneToOne: false
      referencedRelation: "moeda"
      referencedColumns: ["id"]
    }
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
                },"custo_categoria": {
                  Row: {
                    "ajuda_md": string | null,"ativo": boolean,"base_rateio_padrao": string,"codigo": string,"compoe_valor_aduaneiro": boolean,"created_at": string,"created_by": string | null,"entra_na_base_icms": boolean,"grupo": string,"id": string,"nome": string,"ordem": number,"recuperavel": boolean,"tributo_id": string | null,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "ajuda_md"?: string | null,"ativo"?: boolean,"base_rateio_padrao"?: string,"codigo": string,"compoe_valor_aduaneiro"?: boolean,"created_at"?: string,"created_by"?: string | null,"entra_na_base_icms"?: boolean,"grupo": string,"id"?: string,"nome": string,"ordem": number,"recuperavel"?: boolean,"tributo_id"?: string | null,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "ajuda_md"?: string | null,"ativo"?: boolean,"base_rateio_padrao"?: string,"codigo"?: string,"compoe_valor_aduaneiro"?: boolean,"created_at"?: string,"created_by"?: string | null,"entra_na_base_icms"?: boolean,"grupo"?: string,"id"?: string,"nome"?: string,"ordem"?: number,"recuperavel"?: boolean,"tributo_id"?: string | null,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_custo_categoria_tributo"
      columns: ["tributo_id"]
isOneToOne: false
      referencedRelation: "tributo"
      referencedColumns: ["id"]
    }
                  ]
                },"custo_lancamento": {
                  Row: {
                    "anexo_id": string | null,"base_rateio": string | null,"categoria_id": string,"compoe_valor_aduaneiro": boolean,"data_competencia": string,"descricao": string | null,"documento_numero": string | null,"finance_conta_pagar_id": string | null,"id": string,"moeda_id": string,"observacao": string | null,"origem": string,"origem_id": string | null,"pago": boolean,"pago_em": string | null,"parceiro_id": string | null,"processo_id": string,"processo_item_id": string | null,"recuperavel": boolean,"taxa_cambio": number,"tenant_id": string,"tipo": string,"valor": number,"valor_brl": number | null
                  }
                  ComputedFields: never
                  Insert: {
                    "anexo_id"?: string | null,"base_rateio"?: string | null,"categoria_id": string,"compoe_valor_aduaneiro"?: boolean,"data_competencia": string,"descricao"?: string | null,"documento_numero"?: string | null,"finance_conta_pagar_id"?: string | null,"id"?: string,"moeda_id": string,"observacao"?: string | null,"origem"?: string,"origem_id"?: string | null,"pago"?: boolean,"pago_em"?: string | null,"parceiro_id"?: string | null,"processo_id": string,"processo_item_id"?: string | null,"recuperavel"?: boolean,"taxa_cambio"?: number,"tenant_id": string,"tipo": string,"valor": number,"valor_brl"?: never
                  }
                  Update: {
                    "anexo_id"?: string | null,"base_rateio"?: string | null,"categoria_id"?: string,"compoe_valor_aduaneiro"?: boolean,"data_competencia"?: string,"descricao"?: string | null,"documento_numero"?: string | null,"finance_conta_pagar_id"?: string | null,"id"?: string,"moeda_id"?: string,"observacao"?: string | null,"origem"?: string,"origem_id"?: string | null,"pago"?: boolean,"pago_em"?: string | null,"parceiro_id"?: string | null,"processo_id"?: string,"processo_item_id"?: string | null,"recuperavel"?: boolean,"taxa_cambio"?: number,"tenant_id"?: string,"tipo"?: string,"valor"?: number,"valor_brl"?: never
                  }
                  Relationships: [
                    {
      foreignKeyName: "custo_lancamento_anexo_id_fkey"
      columns: ["anexo_id"]
isOneToOne: false
      referencedRelation: "anexo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "custo_lancamento_categoria_id_fkey"
      columns: ["categoria_id"]
isOneToOne: false
      referencedRelation: "custo_categoria"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "custo_lancamento_moeda_id_fkey"
      columns: ["moeda_id"]
isOneToOne: false
      referencedRelation: "moeda"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "custo_lancamento_parceiro_id_fkey"
      columns: ["parceiro_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "custo_lancamento_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "custo_lancamento_processo_item_id_fkey"
      columns: ["processo_item_id"]
isOneToOne: false
      referencedRelation: "processo_item"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "custo_lancamento_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"custo_rateio": {
                  Row: {
                    "base_usada": string,"calculado_em": string,"categoria_id": string,"id": string,"processo_id": string,"processo_item_id": string,"tenant_id": string,"tipo": string,"valor_brl": number
                  }
                  ComputedFields: never
                  Insert: {
                    "base_usada": string,"calculado_em"?: string,"categoria_id": string,"id"?: string,"processo_id": string,"processo_item_id": string,"tenant_id": string,"tipo": string,"valor_brl": number
                  }
                  Update: {
                    "base_usada"?: string,"calculado_em"?: string,"categoria_id"?: string,"id"?: string,"processo_id"?: string,"processo_item_id"?: string,"tenant_id"?: string,"tipo"?: string,"valor_brl"?: number
                  }
                  Relationships: [
                    {
      foreignKeyName: "custo_rateio_categoria_id_fkey"
      columns: ["categoria_id"]
isOneToOne: false
      referencedRelation: "custo_categoria"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "custo_rateio_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "custo_rateio_processo_item_id_fkey"
      columns: ["processo_item_id"]
isOneToOne: false
      referencedRelation: "processo_item"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "custo_rateio_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"decisao_registro": {
                  Row: {
                    "codigo": string,"consequencias_md": string | null,"contexto_md": string,"created_at": string,"created_by": string | null,"decidida_em": string,"decidida_por": string,"decisao_md": string,"entidade_id": string | null,"entidade_tipo": string | null,"id": string,"opcoes_md": string,"revisar_em": string | null,"status": string,"substitui_id": string | null,"tenant_id": string,"tipo": string,"titulo": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "codigo": string,"consequencias_md"?: string | null,"contexto_md": string,"created_at"?: string,"created_by"?: string | null,"decidida_em": string,"decidida_por": string,"decisao_md": string,"entidade_id"?: string | null,"entidade_tipo"?: string | null,"id"?: string,"opcoes_md": string,"revisar_em"?: string | null,"status"?: string,"substitui_id"?: string | null,"tenant_id": string,"tipo": string,"titulo": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "codigo"?: string,"consequencias_md"?: string | null,"contexto_md"?: string,"created_at"?: string,"created_by"?: string | null,"decidida_em"?: string,"decidida_por"?: string,"decisao_md"?: string,"entidade_id"?: string | null,"entidade_tipo"?: string | null,"id"?: string,"opcoes_md"?: string,"revisar_em"?: string | null,"status"?: string,"substitui_id"?: string | null,"tenant_id"?: string,"tipo"?: string,"titulo"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "decisao_registro_substitui_id_fkey"
      columns: ["substitui_id"]
isOneToOne: false
      referencedRelation: "decisao_registro"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "decisao_registro_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"declaracao_adicao": {
                  Row: {
                    "aliq_cofins": number | null,"aliq_icms": number | null,"aliq_ii": number | null,"aliq_ipi": number | null,"aliq_pis": number | null,"created_at": string,"created_by": string | null,"declaracao_id": string,"fabricante_fornecedor_id": string | null,"fornecedor_id": string | null,"id": string,"incoterm_codigo": string | null,"licenca_id": string | null,"ncm_id": string,"numero": number,"pais_origem_id": string | null,"peso_liquido_kg": number | null,"quantidade_estatistica": number | null,"regime_ii": string | null,"tenant_id": string,"updated_at": string,"updated_by": string | null,"valor_aduaneiro_brl": number | null,"valor_antidumping": number | null,"valor_cbs": number | null,"valor_cofins": number | null,"valor_ibs": number | null,"valor_icms": number | null,"valor_ii": number | null,"valor_ipi": number | null,"valor_pis": number | null
                  }
                  ComputedFields: never
                  Insert: {
                    "aliq_cofins"?: number | null,"aliq_icms"?: number | null,"aliq_ii"?: number | null,"aliq_ipi"?: number | null,"aliq_pis"?: number | null,"created_at"?: string,"created_by"?: string | null,"declaracao_id": string,"fabricante_fornecedor_id"?: string | null,"fornecedor_id"?: string | null,"id"?: string,"incoterm_codigo"?: string | null,"licenca_id"?: string | null,"ncm_id": string,"numero": number,"pais_origem_id"?: string | null,"peso_liquido_kg"?: number | null,"quantidade_estatistica"?: number | null,"regime_ii"?: string | null,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null,"valor_aduaneiro_brl"?: number | null,"valor_antidumping"?: number | null,"valor_cbs"?: number | null,"valor_cofins"?: number | null,"valor_ibs"?: number | null,"valor_icms"?: number | null,"valor_ii"?: number | null,"valor_ipi"?: number | null,"valor_pis"?: number | null
                  }
                  Update: {
                    "aliq_cofins"?: number | null,"aliq_icms"?: number | null,"aliq_ii"?: number | null,"aliq_ipi"?: number | null,"aliq_pis"?: number | null,"created_at"?: string,"created_by"?: string | null,"declaracao_id"?: string,"fabricante_fornecedor_id"?: string | null,"fornecedor_id"?: string | null,"id"?: string,"incoterm_codigo"?: string | null,"licenca_id"?: string | null,"ncm_id"?: string,"numero"?: number,"pais_origem_id"?: string | null,"peso_liquido_kg"?: number | null,"quantidade_estatistica"?: number | null,"regime_ii"?: string | null,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null,"valor_aduaneiro_brl"?: number | null,"valor_antidumping"?: number | null,"valor_cbs"?: number | null,"valor_cofins"?: number | null,"valor_ibs"?: number | null,"valor_icms"?: number | null,"valor_ii"?: number | null,"valor_ipi"?: number | null,"valor_pis"?: number | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "declaracao_adicao_declaracao_id_fkey"
      columns: ["declaracao_id"]
isOneToOne: false
      referencedRelation: "declaracao_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "declaracao_adicao_fabricante_fornecedor_id_fkey"
      columns: ["fabricante_fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "declaracao_adicao_fabricante_fornecedor_id_fkey"
      columns: ["fabricante_fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "declaracao_adicao_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "declaracao_adicao_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "declaracao_adicao_licenca_id_fkey"
      columns: ["licenca_id"]
isOneToOne: false
      referencedRelation: "licenca"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "declaracao_adicao_ncm_id_fkey"
      columns: ["ncm_id"]
isOneToOne: false
      referencedRelation: "ncm"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "declaracao_adicao_pais_origem_id_fkey"
      columns: ["pais_origem_id"]
isOneToOne: false
      referencedRelation: "pais"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "declaracao_adicao_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"declaracao_importacao": {
                  Row: {
                    "adquirente_cnpj": string | null,"afrmm": number | null,"base_icms": number | null,"canal": string | null,"consultada_fonte_em": string | null,"created_at": string,"created_by": string | null,"data_canal": string | null,"data_desembaraco": string | null,"data_registro": string | null,"despachante_id": string | null,"encomendante_cnpj": string | null,"extrato_anexo_id": string | null,"frete_brl": number | null,"icms_diferido": number | null,"icms_forma": string | null,"id": string,"importador_cnpj": string,"juros": number | null,"multas": number | null,"numero": string | null,"numero_comprovante": string | null,"observacao_md": string | null,"processo_id": string,"recinto_id": string | null,"retificacoes": number,"seguro_brl": number | null,"status": string,"taxa_siscomex": number | null,"taxas_cambio": NonNullable<Json>,"tenant_id": string,"tipo": string,"total_antidumping": number | null,"total_cbs": number | null,"total_cofins": number | null,"total_ibs": number | null,"total_icms": number | null,"total_ii": number | null,"total_ipi": number | null,"total_is": number | null,"total_pis": number | null,"updated_at": string,"updated_by": string | null,"urf_despacho": string | null,"urf_entrada": string | null,"valor_aduaneiro_brl": number | null,"valor_mercadoria_local_embarque_brl": number | null,"versao": number,"xml_anexo_id": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "adquirente_cnpj"?: string | null,"afrmm"?: number | null,"base_icms"?: number | null,"canal"?: string | null,"consultada_fonte_em"?: string | null,"created_at"?: string,"created_by"?: string | null,"data_canal"?: string | null,"data_desembaraco"?: string | null,"data_registro"?: string | null,"despachante_id"?: string | null,"encomendante_cnpj"?: string | null,"extrato_anexo_id"?: string | null,"frete_brl"?: number | null,"icms_diferido"?: number | null,"icms_forma"?: string | null,"id"?: string,"importador_cnpj": string,"juros"?: number | null,"multas"?: number | null,"numero"?: string | null,"numero_comprovante"?: string | null,"observacao_md"?: string | null,"processo_id": string,"recinto_id"?: string | null,"retificacoes"?: number,"seguro_brl"?: number | null,"status"?: string,"taxa_siscomex"?: number | null,"taxas_cambio"?: NonNullable<Json>,"tenant_id": string,"tipo": string,"total_antidumping"?: number | null,"total_cbs"?: number | null,"total_cofins"?: number | null,"total_ibs"?: number | null,"total_icms"?: number | null,"total_ii"?: number | null,"total_ipi"?: number | null,"total_is"?: number | null,"total_pis"?: number | null,"updated_at"?: string,"updated_by"?: string | null,"urf_despacho"?: string | null,"urf_entrada"?: string | null,"valor_aduaneiro_brl"?: number | null,"valor_mercadoria_local_embarque_brl"?: number | null,"versao"?: number,"xml_anexo_id"?: string | null
                  }
                  Update: {
                    "adquirente_cnpj"?: string | null,"afrmm"?: number | null,"base_icms"?: number | null,"canal"?: string | null,"consultada_fonte_em"?: string | null,"created_at"?: string,"created_by"?: string | null,"data_canal"?: string | null,"data_desembaraco"?: string | null,"data_registro"?: string | null,"despachante_id"?: string | null,"encomendante_cnpj"?: string | null,"extrato_anexo_id"?: string | null,"frete_brl"?: number | null,"icms_diferido"?: number | null,"icms_forma"?: string | null,"id"?: string,"importador_cnpj"?: string,"juros"?: number | null,"multas"?: number | null,"numero"?: string | null,"numero_comprovante"?: string | null,"observacao_md"?: string | null,"processo_id"?: string,"recinto_id"?: string | null,"retificacoes"?: number,"seguro_brl"?: number | null,"status"?: string,"taxa_siscomex"?: number | null,"taxas_cambio"?: NonNullable<Json>,"tenant_id"?: string,"tipo"?: string,"total_antidumping"?: number | null,"total_cbs"?: number | null,"total_cofins"?: number | null,"total_ibs"?: number | null,"total_icms"?: number | null,"total_ii"?: number | null,"total_ipi"?: number | null,"total_is"?: number | null,"total_pis"?: number | null,"updated_at"?: string,"updated_by"?: string | null,"urf_despacho"?: string | null,"urf_entrada"?: string | null,"valor_aduaneiro_brl"?: number | null,"valor_mercadoria_local_embarque_brl"?: number | null,"versao"?: number,"xml_anexo_id"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "declaracao_importacao_despachante_id_fkey"
      columns: ["despachante_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "declaracao_importacao_extrato_anexo_id_fkey"
      columns: ["extrato_anexo_id"]
isOneToOne: false
      referencedRelation: "anexo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "declaracao_importacao_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "declaracao_importacao_recinto_id_fkey"
      columns: ["recinto_id"]
isOneToOne: false
      referencedRelation: "local_logistico"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "declaracao_importacao_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "declaracao_importacao_xml_anexo_id_fkey"
      columns: ["xml_anexo_id"]
isOneToOne: false
      referencedRelation: "anexo"
      referencedColumns: ["id"]
    }
                  ]
                },"declaracao_item": {
                  Row: {
                    "adicao_id": string,"codigo_catalogo": string | null,"created_at": string,"created_by": string | null,"descricao": string,"id": string,"processo_item_id": string | null,"quantidade": number,"sequencia": number,"tenant_id": string,"unidade_id": string | null,"updated_at": string,"updated_by": string | null,"valor_total_moeda": number | null,"valor_unitario": number | null
                  }
                  ComputedFields: never
                  Insert: {
                    "adicao_id": string,"codigo_catalogo"?: string | null,"created_at"?: string,"created_by"?: string | null,"descricao": string,"id"?: string,"processo_item_id"?: string | null,"quantidade": number,"sequencia": number,"tenant_id": string,"unidade_id"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"valor_total_moeda"?: number | null,"valor_unitario"?: number | null
                  }
                  Update: {
                    "adicao_id"?: string,"codigo_catalogo"?: string | null,"created_at"?: string,"created_by"?: string | null,"descricao"?: string,"id"?: string,"processo_item_id"?: string | null,"quantidade"?: number,"sequencia"?: number,"tenant_id"?: string,"unidade_id"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"valor_total_moeda"?: number | null,"valor_unitario"?: number | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "declaracao_item_adicao_id_fkey"
      columns: ["adicao_id"]
isOneToOne: false
      referencedRelation: "declaracao_adicao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "declaracao_item_processo_item_id_fkey"
      columns: ["processo_item_id"]
isOneToOne: false
      referencedRelation: "processo_item"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "declaracao_item_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "declaracao_item_unidade_id_fkey"
      columns: ["unidade_id"]
isOneToOne: false
      referencedRelation: "unidade_medida"
      referencedColumns: ["id"]
    }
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
                },"despesa_parceiro": {
                  Row: {
                    "acima_da_tabela": boolean,"anexo_id": string | null,"aprovada_em": string | null,"aprovada_por": string | null,"created_at": string,"created_by": string | null,"custo_categoria_id": string,"custo_lancamento_id": string | null,"data": string,"descricao": string,"documento_numero": string | null,"id": string,"moeda_id": string,"motivo_glosa": string | null,"parceiro_id": string,"prestacao_id": string | null,"processo_id": string,"status": string,"tenant_id": string,"updated_at": string,"updated_by": string | null,"valor": number,"valor_tabela": number | null
                  }
                  ComputedFields: never
                  Insert: {
                    "acima_da_tabela"?: boolean,"anexo_id"?: string | null,"aprovada_em"?: string | null,"aprovada_por"?: string | null,"created_at"?: string,"created_by"?: string | null,"custo_categoria_id": string,"custo_lancamento_id"?: string | null,"data": string,"descricao": string,"documento_numero"?: string | null,"id"?: string,"moeda_id": string,"motivo_glosa"?: string | null,"parceiro_id": string,"prestacao_id"?: string | null,"processo_id": string,"status"?: string,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null,"valor": number,"valor_tabela"?: number | null
                  }
                  Update: {
                    "acima_da_tabela"?: boolean,"anexo_id"?: string | null,"aprovada_em"?: string | null,"aprovada_por"?: string | null,"created_at"?: string,"created_by"?: string | null,"custo_categoria_id"?: string,"custo_lancamento_id"?: string | null,"data"?: string,"descricao"?: string,"documento_numero"?: string | null,"id"?: string,"moeda_id"?: string,"motivo_glosa"?: string | null,"parceiro_id"?: string,"prestacao_id"?: string | null,"processo_id"?: string,"status"?: string,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null,"valor"?: number,"valor_tabela"?: number | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "despesa_parceiro_anexo_id_fkey"
      columns: ["anexo_id"]
isOneToOne: false
      referencedRelation: "anexo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "despesa_parceiro_custo_categoria_id_fkey"
      columns: ["custo_categoria_id"]
isOneToOne: false
      referencedRelation: "custo_categoria"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "despesa_parceiro_moeda_id_fkey"
      columns: ["moeda_id"]
isOneToOne: false
      referencedRelation: "moeda"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "despesa_parceiro_parceiro_id_fkey"
      columns: ["parceiro_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "despesa_parceiro_prestacao_id_fkey"
      columns: ["prestacao_id"]
isOneToOne: false
      referencedRelation: "prestacao_contas"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "despesa_parceiro_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "despesa_parceiro_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fk_despesa_parceiro_custo_lancamento_id"
      columns: ["custo_lancamento_id"]
isOneToOne: false
      referencedRelation: "custo_lancamento"
      referencedColumns: ["id"]
    }
                  ]
                },"dica_contextual": {
                  Row: {
                    "artigo_id": string | null,"ativo": boolean,"chave": string,"created_at": string,"created_by": string | null,"glossario_termo_id": string | null,"gravidade": string,"id": string,"tenant_id": string,"texto_md": string,"titulo": string | null,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "artigo_id"?: string | null,"ativo"?: boolean,"chave": string,"created_at"?: string,"created_by"?: string | null,"glossario_termo_id"?: string | null,"gravidade"?: string,"id"?: string,"tenant_id": string,"texto_md": string,"titulo"?: string | null,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "artigo_id"?: string | null,"ativo"?: boolean,"chave"?: string,"created_at"?: string,"created_by"?: string | null,"glossario_termo_id"?: string | null,"gravidade"?: string,"id"?: string,"tenant_id"?: string,"texto_md"?: string,"titulo"?: string | null,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "dica_contextual_artigo_id_fkey"
      columns: ["artigo_id"]
isOneToOne: false
      referencedRelation: "conhecimento_artigo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "dica_contextual_glossario_termo_id_fkey"
      columns: ["glossario_termo_id"]
isOneToOne: false
      referencedRelation: "glossario_termo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "dica_contextual_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"documento_tipo": {
                  Row: {
                    "aplica_modais": (string)[],"aplica_modalidades": (string)[],"ativo": boolean,"campos_conferencia": NonNullable<Json>,"codigo": string,"created_at": string,"created_by": string | null,"descricao_md": string,"emissor": string,"etapa_exigida_codigo": string | null,"id": string,"nome": string,"nome_en": string | null,"ordem": number | null,"original_fisico": boolean,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "aplica_modais"?: (string)[],"aplica_modalidades"?: (string)[],"ativo"?: boolean,"campos_conferencia"?: NonNullable<Json>,"codigo": string,"created_at"?: string,"created_by"?: string | null,"descricao_md": string,"emissor": string,"etapa_exigida_codigo"?: string | null,"id"?: string,"nome": string,"nome_en"?: string | null,"ordem"?: number | null,"original_fisico"?: boolean,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "aplica_modais"?: (string)[],"aplica_modalidades"?: (string)[],"ativo"?: boolean,"campos_conferencia"?: NonNullable<Json>,"codigo"?: string,"created_at"?: string,"created_by"?: string | null,"descricao_md"?: string,"emissor"?: string,"etapa_exigida_codigo"?: string | null,"id"?: string,"nome"?: string,"nome_en"?: string | null,"ordem"?: number | null,"original_fisico"?: boolean,"updated_at"?: string,"updated_by"?: string | null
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
                },"embarque": {
                  Row: {
                    "afrmm_pago": boolean,"afrmm_pago_em": string | null,"agente_carga_id": string | null,"armador_id": string | null,"armazenagem_periodo_fim": string | null,"ata": string | null,"atd": string | null,"awb": string | null,"bl_house": string | null,"bl_liberado": boolean,"bl_liberado_em": string | null,"bl_master": string | null,"bl_rascunho_aprovado": boolean,"bl_rascunho_aprovado_por": string | null,"cbm": number | null,"ce_mercante": string | null,"codigo_rastreio_courier": string | null,"cotacao_frete_id": string | null,"created_at": string,"created_by": string | null,"data_descarga": string | null,"data_limite_carga": string | null,"data_limite_documentos": string | null,"data_presenca_carga": string | null,"destino_id": string | null,"eta": string | null,"eta_avisada": string | null,"eta_original": string | null,"etd": string | null,"free_time_conta_dia_base": boolean,"free_time_contado_de": string,"free_time_dias": number | null,"free_time_fim": string | null,"frete_moeda_id": string | null,"frete_pagamento": string | null,"frete_valor": number | null,"id": string,"imo": string | null,"local_devolucao_vazio": string | null,"modal": string,"navio": string | null,"numero_reserva": string | null,"observacao": string | null,"origem_id": string | null,"peso_bruto_kg": number | null,"processo_id": string,"rastreio_ativado_em": string | null,"rastreio_ativo": boolean,"rastreio_fonte_id": string | null,"rastreio_id_externo": string | null,"rastreio_situacao": string,"rastreio_ultima_consulta": string | null,"rastreio_ultima_mudanca": string | null,"sequencia": number,"status": string,"tenant_id": string,"terminal_destino_id": string | null,"tipo_conhecimento": string | null,"transbordo_id": string | null,"ultima_latitude": number | null,"ultima_longitude": number | null,"updated_at": string,"updated_by": string | null,"viagem": string | null,"volumes": number | null
                  }
                  ComputedFields: never
                  Insert: {
                    "afrmm_pago"?: boolean,"afrmm_pago_em"?: string | null,"agente_carga_id"?: string | null,"armador_id"?: string | null,"armazenagem_periodo_fim"?: string | null,"ata"?: string | null,"atd"?: string | null,"awb"?: string | null,"bl_house"?: string | null,"bl_liberado"?: boolean,"bl_liberado_em"?: string | null,"bl_master"?: string | null,"bl_rascunho_aprovado"?: boolean,"bl_rascunho_aprovado_por"?: string | null,"cbm"?: number | null,"ce_mercante"?: string | null,"codigo_rastreio_courier"?: string | null,"cotacao_frete_id"?: string | null,"created_at"?: string,"created_by"?: string | null,"data_descarga"?: string | null,"data_limite_carga"?: string | null,"data_limite_documentos"?: string | null,"data_presenca_carga"?: string | null,"destino_id"?: string | null,"eta"?: string | null,"eta_avisada"?: string | null,"eta_original"?: string | null,"etd"?: string | null,"free_time_conta_dia_base"?: boolean,"free_time_contado_de"?: string,"free_time_dias"?: number | null,"free_time_fim"?: string | null,"frete_moeda_id"?: string | null,"frete_pagamento"?: string | null,"frete_valor"?: number | null,"id"?: string,"imo"?: string | null,"local_devolucao_vazio"?: string | null,"modal": string,"navio"?: string | null,"numero_reserva"?: string | null,"observacao"?: string | null,"origem_id"?: string | null,"peso_bruto_kg"?: number | null,"processo_id": string,"rastreio_ativado_em"?: string | null,"rastreio_ativo"?: boolean,"rastreio_fonte_id"?: string | null,"rastreio_id_externo"?: string | null,"rastreio_situacao"?: string,"rastreio_ultima_consulta"?: string | null,"rastreio_ultima_mudanca"?: string | null,"sequencia"?: number,"status"?: string,"tenant_id": string,"terminal_destino_id"?: string | null,"tipo_conhecimento"?: string | null,"transbordo_id"?: string | null,"ultima_latitude"?: number | null,"ultima_longitude"?: number | null,"updated_at"?: string,"updated_by"?: string | null,"viagem"?: string | null,"volumes"?: number | null
                  }
                  Update: {
                    "afrmm_pago"?: boolean,"afrmm_pago_em"?: string | null,"agente_carga_id"?: string | null,"armador_id"?: string | null,"armazenagem_periodo_fim"?: string | null,"ata"?: string | null,"atd"?: string | null,"awb"?: string | null,"bl_house"?: string | null,"bl_liberado"?: boolean,"bl_liberado_em"?: string | null,"bl_master"?: string | null,"bl_rascunho_aprovado"?: boolean,"bl_rascunho_aprovado_por"?: string | null,"cbm"?: number | null,"ce_mercante"?: string | null,"codigo_rastreio_courier"?: string | null,"cotacao_frete_id"?: string | null,"created_at"?: string,"created_by"?: string | null,"data_descarga"?: string | null,"data_limite_carga"?: string | null,"data_limite_documentos"?: string | null,"data_presenca_carga"?: string | null,"destino_id"?: string | null,"eta"?: string | null,"eta_avisada"?: string | null,"eta_original"?: string | null,"etd"?: string | null,"free_time_conta_dia_base"?: boolean,"free_time_contado_de"?: string,"free_time_dias"?: number | null,"free_time_fim"?: string | null,"frete_moeda_id"?: string | null,"frete_pagamento"?: string | null,"frete_valor"?: number | null,"id"?: string,"imo"?: string | null,"local_devolucao_vazio"?: string | null,"modal"?: string,"navio"?: string | null,"numero_reserva"?: string | null,"observacao"?: string | null,"origem_id"?: string | null,"peso_bruto_kg"?: number | null,"processo_id"?: string,"rastreio_ativado_em"?: string | null,"rastreio_ativo"?: boolean,"rastreio_fonte_id"?: string | null,"rastreio_id_externo"?: string | null,"rastreio_situacao"?: string,"rastreio_ultima_consulta"?: string | null,"rastreio_ultima_mudanca"?: string | null,"sequencia"?: number,"status"?: string,"tenant_id"?: string,"terminal_destino_id"?: string | null,"tipo_conhecimento"?: string | null,"transbordo_id"?: string | null,"ultima_latitude"?: number | null,"ultima_longitude"?: number | null,"updated_at"?: string,"updated_by"?: string | null,"viagem"?: string | null,"volumes"?: number | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "embarque_agente_carga_id_fkey"
      columns: ["agente_carga_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "embarque_armador_id_fkey"
      columns: ["armador_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "embarque_destino_id_fkey"
      columns: ["destino_id"]
isOneToOne: false
      referencedRelation: "local_logistico"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "embarque_frete_moeda_id_fkey"
      columns: ["frete_moeda_id"]
isOneToOne: false
      referencedRelation: "moeda"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "embarque_origem_id_fkey"
      columns: ["origem_id"]
isOneToOne: false
      referencedRelation: "local_logistico"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "embarque_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "embarque_rastreio_fonte_id_fkey"
      columns: ["rastreio_fonte_id"]
isOneToOne: false
      referencedRelation: "fonte_dados"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "embarque_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "embarque_terminal_destino_id_fkey"
      columns: ["terminal_destino_id"]
isOneToOne: false
      referencedRelation: "local_logistico"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "embarque_transbordo_id_fkey"
      columns: ["transbordo_id"]
isOneToOne: false
      referencedRelation: "local_logistico"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fk_embarque_cotacao_frete_id"
      columns: ["cotacao_frete_id"]
isOneToOne: false
      referencedRelation: "cotacao_frete"
      referencedColumns: ["id"]
    }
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
                },"empresa_habilitacao": {
                  Row: {
                    "anexo_id": string | null,"cancelado_em": string | null,"cancelado_por": string | null,"created_at": string,"created_by": string | null,"emitido_em": string | null,"empresa_id": string,"id": string,"motivo_cancelamento": string | null,"numero": string | null,"observacao": string | null,"orgao_id": string | null,"parceiro_id": string | null,"situacao": string,"tenant_id": string,"tipo": string,"updated_at": string,"updated_by": string | null,"valido_ate": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "anexo_id"?: string | null,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"created_at"?: string,"created_by"?: string | null,"emitido_em"?: string | null,"empresa_id": string,"id"?: string,"motivo_cancelamento"?: string | null,"numero"?: string | null,"observacao"?: string | null,"orgao_id"?: string | null,"parceiro_id"?: string | null,"situacao"?: string,"tenant_id": string,"tipo": string,"updated_at"?: string,"updated_by"?: string | null,"valido_ate"?: string | null
                  }
                  Update: {
                    "anexo_id"?: string | null,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"created_at"?: string,"created_by"?: string | null,"emitido_em"?: string | null,"empresa_id"?: string,"id"?: string,"motivo_cancelamento"?: string | null,"numero"?: string | null,"observacao"?: string | null,"orgao_id"?: string | null,"parceiro_id"?: string | null,"situacao"?: string,"tenant_id"?: string,"tipo"?: string,"updated_at"?: string,"updated_by"?: string | null,"valido_ate"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "empresa_habilitacao_empresa_id_fkey"
      columns: ["empresa_id"]
isOneToOne: false
      referencedRelation: "empresa"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "empresa_habilitacao_orgao_id_fkey"
      columns: ["orgao_id"]
isOneToOne: false
      referencedRelation: "orgao_anuente"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "empresa_habilitacao_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fk_empresa_habilitacao_parceiro"
      columns: ["parceiro_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fk_empresa_habilitacao_parceiro_id"
      columns: ["parceiro_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    }
                  ]
                },"escala_navio": {
                  Row: {
                    "armador_bruto": string | null,"atracacao_prevista": string | null,"atracacao_real": string | null,"chegada_prevista": string | null,"coletado_em": string,"created_at": string,"created_by": string | null,"fonte_id": string | null,"id": string,"imo": string | null,"local_id": string,"navio": string,"saida_prevista": string | null,"situacao": string | null,"tenant_id": string,"updated_at": string,"updated_by": string | null,"viagem": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "armador_bruto"?: string | null,"atracacao_prevista"?: string | null,"atracacao_real"?: string | null,"chegada_prevista"?: string | null,"coletado_em"?: string,"created_at"?: string,"created_by"?: string | null,"fonte_id"?: string | null,"id"?: string,"imo"?: string | null,"local_id": string,"navio": string,"saida_prevista"?: string | null,"situacao"?: string | null,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null,"viagem"?: string | null
                  }
                  Update: {
                    "armador_bruto"?: string | null,"atracacao_prevista"?: string | null,"atracacao_real"?: string | null,"chegada_prevista"?: string | null,"coletado_em"?: string,"created_at"?: string,"created_by"?: string | null,"fonte_id"?: string | null,"id"?: string,"imo"?: string | null,"local_id"?: string,"navio"?: string,"saida_prevista"?: string | null,"situacao"?: string | null,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null,"viagem"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "escala_navio_fonte_id_fkey"
      columns: ["fonte_id"]
isOneToOne: false
      referencedRelation: "fonte_dados"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "escala_navio_local_id_fkey"
      columns: ["local_id"]
isOneToOne: false
      referencedRelation: "local_logistico"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "escala_navio_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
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
                },"exigencia_fiscal": {
                  Row: {
                    "aberta_em": string,"atendida_em": string | null,"created_at": string,"created_by": string | null,"declaracao_id": string,"descricao_md": string,"id": string,"multa_brl": number | null,"ocorrencia_id": string | null,"prazo": string | null,"resposta_md": string | null,"status": string,"tenant_id": string,"tipo": string | null,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "aberta_em"?: string,"atendida_em"?: string | null,"created_at"?: string,"created_by"?: string | null,"declaracao_id": string,"descricao_md": string,"id"?: string,"multa_brl"?: number | null,"ocorrencia_id"?: string | null,"prazo"?: string | null,"resposta_md"?: string | null,"status"?: string,"tenant_id": string,"tipo"?: string | null,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "aberta_em"?: string,"atendida_em"?: string | null,"created_at"?: string,"created_by"?: string | null,"declaracao_id"?: string,"descricao_md"?: string,"id"?: string,"multa_brl"?: number | null,"ocorrencia_id"?: string | null,"prazo"?: string | null,"resposta_md"?: string | null,"status"?: string,"tenant_id"?: string,"tipo"?: string | null,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "exigencia_fiscal_declaracao_id_fkey"
      columns: ["declaracao_id"]
isOneToOne: false
      referencedRelation: "declaracao_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "exigencia_fiscal_ocorrencia_id_fkey"
      columns: ["ocorrencia_id"]
isOneToOne: false
      referencedRelation: "ocorrencia"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "exigencia_fiscal_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"exposicao_cambial": {
                  Row: {
                    "data": string,"empresa_id": string,"id": string,"moeda_id": string,"taxa_do_dia": number | null,"taxa_media_orcada": number | null,"tenant_id": string,"valor_em_aberto": number,"valor_protegido": number,"variacao_brl": number | null
                  }
                  ComputedFields: never
                  Insert: {
                    "data": string,"empresa_id": string,"id"?: string,"moeda_id": string,"taxa_do_dia"?: number | null,"taxa_media_orcada"?: number | null,"tenant_id": string,"valor_em_aberto": number,"valor_protegido"?: number,"variacao_brl"?: never
                  }
                  Update: {
                    "data"?: string,"empresa_id"?: string,"id"?: string,"moeda_id"?: string,"taxa_do_dia"?: number | null,"taxa_media_orcada"?: number | null,"tenant_id"?: string,"valor_em_aberto"?: number,"valor_protegido"?: number,"variacao_brl"?: never
                  }
                  Relationships: [
                    {
      foreignKeyName: "exposicao_cambial_empresa_id_fkey"
      columns: ["empresa_id"]
isOneToOne: false
      referencedRelation: "empresa"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "exposicao_cambial_moeda_id_fkey"
      columns: ["moeda_id"]
isOneToOne: false
      referencedRelation: "moeda"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "exposicao_cambial_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"fechamento_processo": {
                  Row: {
                    "custo_logistico_brl": number | null,"custo_previsto_brl": number | null,"custo_realizado_brl": number | null,"custos_extras_brl": number | null,"economia_vs_nacional_brl": number | null,"economia_vs_nacional_pct": number | null,"fator_nacionalizacao": number | null,"fechado_em": string,"fechado_por": string,"id": string,"lead_time_por_etapa": NonNullable<Json>,"lead_time_total_dias": number | null,"licoes_md": string | null,"memoria": NonNullable<Json>,"processo_id": string,"taxa_cambio_media": number | null,"tenant_id": string,"tributos_brl": number | null,"tributos_recuperaveis_brl": number | null,"variacao_pct": number | null
                  }
                  ComputedFields: never
                  Insert: {
                    "custo_logistico_brl"?: number | null,"custo_previsto_brl"?: number | null,"custo_realizado_brl"?: number | null,"custos_extras_brl"?: number | null,"economia_vs_nacional_brl"?: number | null,"economia_vs_nacional_pct"?: number | null,"fator_nacionalizacao"?: number | null,"fechado_em"?: string,"fechado_por": string,"id"?: string,"lead_time_por_etapa"?: NonNullable<Json>,"lead_time_total_dias"?: number | null,"licoes_md"?: string | null,"memoria"?: NonNullable<Json>,"processo_id": string,"taxa_cambio_media"?: number | null,"tenant_id": string,"tributos_brl"?: number | null,"tributos_recuperaveis_brl"?: number | null,"variacao_pct"?: number | null
                  }
                  Update: {
                    "custo_logistico_brl"?: number | null,"custo_previsto_brl"?: number | null,"custo_realizado_brl"?: number | null,"custos_extras_brl"?: number | null,"economia_vs_nacional_brl"?: number | null,"economia_vs_nacional_pct"?: number | null,"fator_nacionalizacao"?: number | null,"fechado_em"?: string,"fechado_por"?: string,"id"?: string,"lead_time_por_etapa"?: NonNullable<Json>,"lead_time_total_dias"?: number | null,"licoes_md"?: string | null,"memoria"?: NonNullable<Json>,"processo_id"?: string,"taxa_cambio_media"?: number | null,"tenant_id"?: string,"tributos_brl"?: number | null,"tributos_recuperaveis_brl"?: number | null,"variacao_pct"?: number | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fechamento_processo_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: true
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fechamento_processo_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"feriado": {
                  Row: {
                    "created_at": string,"created_by": string | null,"data_fim": string,"data_inicio": string,"fonte": string | null,"id": string,"impacto_md": string | null,"nome": string,"pais_id": string,"tipo": string,"uf_id": string | null,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"created_by"?: string | null,"data_fim": string,"data_inicio": string,"fonte"?: string | null,"id"?: string,"impacto_md"?: string | null,"nome": string,"pais_id": string,"tipo": string,"uf_id"?: string | null,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "created_at"?: string,"created_by"?: string | null,"data_fim"?: string,"data_inicio"?: string,"fonte"?: string | null,"id"?: string,"impacto_md"?: string | null,"nome"?: string,"pais_id"?: string,"tipo"?: string,"uf_id"?: string | null,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_feriado_pais"
      columns: ["pais_id"]
isOneToOne: false
      referencedRelation: "pais"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fk_feriado_uf"
      columns: ["uf_id"]
isOneToOne: false
      referencedRelation: "uf"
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
                },"fornecedor_avaliacao": {
                  Row: {
                    "avaliado_por": string,"cancelado_em": string | null,"cancelado_por": string | null,"comentario": string | null,"compraria_de_novo": boolean | null,"created_at": string,"created_by": string | null,"fornecedor_id": string,"id": string,"motivo_cancelamento": string | null,"nota_comunicacao": number | null,"nota_documentos": number | null,"nota_flexibilidade": number | null,"nota_prazo": number | null,"nota_preco": number | null,"nota_qualidade": number | null,"processo_id": string | null,"tenant_id": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "avaliado_por"?: string,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"comentario"?: string | null,"compraria_de_novo"?: boolean | null,"created_at"?: string,"created_by"?: string | null,"fornecedor_id": string,"id"?: string,"motivo_cancelamento"?: string | null,"nota_comunicacao"?: number | null,"nota_documentos"?: number | null,"nota_flexibilidade"?: number | null,"nota_prazo"?: number | null,"nota_preco"?: number | null,"nota_qualidade"?: number | null,"processo_id"?: string | null,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "avaliado_por"?: string,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"comentario"?: string | null,"compraria_de_novo"?: boolean | null,"created_at"?: string,"created_by"?: string | null,"fornecedor_id"?: string,"id"?: string,"motivo_cancelamento"?: string | null,"nota_comunicacao"?: number | null,"nota_documentos"?: number | null,"nota_flexibilidade"?: number | null,"nota_prazo"?: number | null,"nota_preco"?: number | null,"nota_qualidade"?: number | null,"processo_id"?: string | null,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_fornecedor_avaliacao_processo_id"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fornecedor_avaliacao_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fornecedor_avaliacao_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "fornecedor_avaliacao_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"fornecedor_certificacao": {
                  Row: {
                    "anexo_id": string | null,"cancelado_em": string | null,"cancelado_por": string | null,"created_at": string,"created_by": string | null,"emissor": string | null,"emitido_em": string | null,"fornecedor_id": string,"id": string,"motivo_cancelamento": string | null,"numero": string | null,"tenant_id": string,"tipo": string,"updated_at": string,"updated_by": string | null,"valido_ate": string | null,"verificado": boolean,"verificado_como": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "anexo_id"?: string | null,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"created_at"?: string,"created_by"?: string | null,"emissor"?: string | null,"emitido_em"?: string | null,"fornecedor_id": string,"id"?: string,"motivo_cancelamento"?: string | null,"numero"?: string | null,"tenant_id": string,"tipo": string,"updated_at"?: string,"updated_by"?: string | null,"valido_ate"?: string | null,"verificado"?: boolean,"verificado_como"?: string | null
                  }
                  Update: {
                    "anexo_id"?: string | null,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"created_at"?: string,"created_by"?: string | null,"emissor"?: string | null,"emitido_em"?: string | null,"fornecedor_id"?: string,"id"?: string,"motivo_cancelamento"?: string | null,"numero"?: string | null,"tenant_id"?: string,"tipo"?: string,"updated_at"?: string,"updated_by"?: string | null,"valido_ate"?: string | null,"verificado"?: boolean,"verificado_como"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fornecedor_certificacao_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fornecedor_certificacao_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "fornecedor_certificacao_tenant_id_fkey"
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
                },"fornecedor_contato": {
                  Row: {
                    "ativo": boolean,"cancelado_em": string | null,"cancelado_por": string | null,"cargo": string | null,"created_at": string,"created_by": string | null,"email": string | null,"fornecedor_id": string,"fuso_horario": string,"id": string,"idioma": string,"motivo_cancelamento": string | null,"nome": string,"observacao": string | null,"plataforma_id": string | null,"principal": boolean,"telefone": string | null,"tenant_id": string,"updated_at": string,"updated_by": string | null,"wechat_id": string | null,"whatsapp": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "ativo"?: boolean,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"cargo"?: string | null,"created_at"?: string,"created_by"?: string | null,"email"?: string | null,"fornecedor_id": string,"fuso_horario"?: string,"id"?: string,"idioma"?: string,"motivo_cancelamento"?: string | null,"nome": string,"observacao"?: string | null,"plataforma_id"?: string | null,"principal"?: boolean,"telefone"?: string | null,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null,"wechat_id"?: string | null,"whatsapp"?: string | null
                  }
                  Update: {
                    "ativo"?: boolean,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"cargo"?: string | null,"created_at"?: string,"created_by"?: string | null,"email"?: string | null,"fornecedor_id"?: string,"fuso_horario"?: string,"id"?: string,"idioma"?: string,"motivo_cancelamento"?: string | null,"nome"?: string,"observacao"?: string | null,"plataforma_id"?: string | null,"principal"?: boolean,"telefone"?: string | null,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null,"wechat_id"?: string | null,"whatsapp"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fornecedor_contato_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fornecedor_contato_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "fornecedor_contato_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"fornecedor_dado_bancario": {
                  Row: {
                    "alterado_por": string,"anexo_id": string | null,"ativo": boolean,"banco": string,"beneficiario": string,"beneficiario_confere_razao_social": boolean,"cancelado_em": string | null,"cancelado_por": string | null,"conta": string,"conta_algoritmo": string,"conta_hash": string | null,"conta_iv": string | null,"created_at": string,"created_by": string | null,"endereco_banco": string | null,"excecao_titular_motivo": string | null,"excecao_titular_por": string | null,"fornecedor_id": string | null,"id": string,"metodo_verificacao": string | null,"moeda_id": string,"motivo_cancelamento": string | null,"pais_banco_id": string,"parceiro_id": string | null,"substitui_id": string | null,"swift": string,"tenant_id": string,"updated_at": string,"updated_by": string | null,"verificado": boolean,"verificado_em": string | null,"verificado_por": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "alterado_por"?: string,"anexo_id"?: string | null,"ativo"?: boolean,"banco": string,"beneficiario": string,"beneficiario_confere_razao_social"?: boolean,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"conta": string,"conta_algoritmo"?: string,"conta_hash"?: string | null,"conta_iv"?: string | null,"created_at"?: string,"created_by"?: string | null,"endereco_banco"?: string | null,"excecao_titular_motivo"?: string | null,"excecao_titular_por"?: string | null,"fornecedor_id"?: string | null,"id"?: string,"metodo_verificacao"?: string | null,"moeda_id": string,"motivo_cancelamento"?: string | null,"pais_banco_id": string,"parceiro_id"?: string | null,"substitui_id"?: string | null,"swift": string,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null,"verificado"?: boolean,"verificado_em"?: string | null,"verificado_por"?: string | null
                  }
                  Update: {
                    "alterado_por"?: string,"anexo_id"?: string | null,"ativo"?: boolean,"banco"?: string,"beneficiario"?: string,"beneficiario_confere_razao_social"?: boolean,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"conta"?: string,"conta_algoritmo"?: string,"conta_hash"?: string | null,"conta_iv"?: string | null,"created_at"?: string,"created_by"?: string | null,"endereco_banco"?: string | null,"excecao_titular_motivo"?: string | null,"excecao_titular_por"?: string | null,"fornecedor_id"?: string | null,"id"?: string,"metodo_verificacao"?: string | null,"moeda_id"?: string,"motivo_cancelamento"?: string | null,"pais_banco_id"?: string,"parceiro_id"?: string | null,"substitui_id"?: string | null,"swift"?: string,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null,"verificado"?: boolean,"verificado_em"?: string | null,"verificado_por"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fornecedor_dado_bancario_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fornecedor_dado_bancario_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "fornecedor_dado_bancario_moeda_id_fkey"
      columns: ["moeda_id"]
isOneToOne: false
      referencedRelation: "moeda"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fornecedor_dado_bancario_pais_banco_id_fkey"
      columns: ["pais_banco_id"]
isOneToOne: false
      referencedRelation: "pais"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fornecedor_dado_bancario_parceiro_id_fkey"
      columns: ["parceiro_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fornecedor_dado_bancario_substitui_id_fkey"
      columns: ["substitui_id"]
isOneToOne: false
      referencedRelation: "fornecedor_dado_bancario"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fornecedor_dado_bancario_tenant_id_fkey"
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
                },"fornecedor_oferta": {
                  Row: {
                    "cancelado_em": string | null,"cancelado_por": string | null,"coletado_em": string,"created_at": string,"created_by": string | null,"descricao": string,"fornecedor_id": string,"foto_url": string | null,"id": string,"moeda_id": string | null,"moq": number | null,"motivo_cancelamento": string | null,"origem": string,"prazo_producao_dias": number | null,"preco_max": number | null,"preco_min": number | null,"produto_id": string | null,"referencia_fornecedor": string | null,"tenant_id": string,"tipo_produto": string | null,"unidade_id": string | null,"updated_at": string,"updated_by": string | null,"url": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "cancelado_em"?: string | null,"cancelado_por"?: string | null,"coletado_em": string,"created_at"?: string,"created_by"?: string | null,"descricao": string,"fornecedor_id": string,"foto_url"?: string | null,"id"?: string,"moeda_id"?: string | null,"moq"?: number | null,"motivo_cancelamento"?: string | null,"origem": string,"prazo_producao_dias"?: number | null,"preco_max"?: number | null,"preco_min"?: number | null,"produto_id"?: string | null,"referencia_fornecedor"?: string | null,"tenant_id": string,"tipo_produto"?: string | null,"unidade_id"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"url"?: string | null
                  }
                  Update: {
                    "cancelado_em"?: string | null,"cancelado_por"?: string | null,"coletado_em"?: string,"created_at"?: string,"created_by"?: string | null,"descricao"?: string,"fornecedor_id"?: string,"foto_url"?: string | null,"id"?: string,"moeda_id"?: string | null,"moq"?: number | null,"motivo_cancelamento"?: string | null,"origem"?: string,"prazo_producao_dias"?: number | null,"preco_max"?: number | null,"preco_min"?: number | null,"produto_id"?: string | null,"referencia_fornecedor"?: string | null,"tenant_id"?: string,"tipo_produto"?: string | null,"unidade_id"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"url"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fornecedor_oferta_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fornecedor_oferta_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "fornecedor_oferta_moeda_id_fkey"
      columns: ["moeda_id"]
isOneToOne: false
      referencedRelation: "moeda"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fornecedor_oferta_produto_id_fkey"
      columns: ["produto_id"]
isOneToOne: false
      referencedRelation: "produto"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fornecedor_oferta_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fornecedor_oferta_unidade_id_fkey"
      columns: ["unidade_id"]
isOneToOne: false
      referencedRelation: "unidade_medida"
      referencedColumns: ["id"]
    }
                  ]
                },"fornecedor_perfil_plataforma": {
                  Row: {
                    "anos_na_plataforma": number | null,"area_m2": number | null,"auditada": boolean,"auditora": string | null,"cancelado_em": string | null,"cancelado_por": string | null,"coletado_em": string,"created_at": string,"created_by": string | null,"dados": NonNullable<Json>,"fornecedor_id": string,"funcionarios": number | null,"id": string,"id_externo": string | null,"motivo_cancelamento": string | null,"nota": number | null,"plataforma": Database["public"]['Enums']["plataforma_fornecedor"],"relatorio_auditoria_anexo_id": string | null,"selos": (string)[],"tempo_resposta_h": number | null,"tenant_id": string,"tipo_empresa_declarado": string | null,"updated_at": string,"updated_by": string | null,"url": string
                  }
                  ComputedFields: never
                  Insert: {
                    "anos_na_plataforma"?: number | null,"area_m2"?: number | null,"auditada"?: boolean,"auditora"?: string | null,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"coletado_em": string,"created_at"?: string,"created_by"?: string | null,"dados"?: NonNullable<Json>,"fornecedor_id": string,"funcionarios"?: number | null,"id"?: string,"id_externo"?: string | null,"motivo_cancelamento"?: string | null,"nota"?: number | null,"plataforma": Database["public"]['Enums']["plataforma_fornecedor"],"relatorio_auditoria_anexo_id"?: string | null,"selos"?: (string)[],"tempo_resposta_h"?: number | null,"tenant_id": string,"tipo_empresa_declarado"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"url": string
                  }
                  Update: {
                    "anos_na_plataforma"?: number | null,"area_m2"?: number | null,"auditada"?: boolean,"auditora"?: string | null,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"coletado_em"?: string,"created_at"?: string,"created_by"?: string | null,"dados"?: NonNullable<Json>,"fornecedor_id"?: string,"funcionarios"?: number | null,"id"?: string,"id_externo"?: string | null,"motivo_cancelamento"?: string | null,"nota"?: number | null,"plataforma"?: Database["public"]['Enums']["plataforma_fornecedor"],"relatorio_auditoria_anexo_id"?: string | null,"selos"?: (string)[],"tempo_resposta_h"?: number | null,"tenant_id"?: string,"tipo_empresa_declarado"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"url"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "fornecedor_perfil_plataforma_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fornecedor_perfil_plataforma_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "fornecedor_perfil_plataforma_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"glossario_termo": {
                  Row: {
                    "artigo_id": string | null,"busca": unknown,"categoria": string,"created_at": string,"created_by": string | null,"definicao": string,"exemplo": string | null,"id": string,"sigla": string | null,"tenant_id": string,"termo": string,"termo_en": string | null,"termo_zh": string | null,"updated_at": string,"updated_by": string | null,"ver_tambem": (string)[] | null
                  }
                  ComputedFields: never
                  Insert: {
                    "artigo_id"?: string | null,"busca"?: unknown,"categoria": string,"created_at"?: string,"created_by"?: string | null,"definicao": string,"exemplo"?: string | null,"id"?: string,"sigla"?: string | null,"tenant_id": string,"termo": string,"termo_en"?: string | null,"termo_zh"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"ver_tambem"?: (string)[] | null
                  }
                  Update: {
                    "artigo_id"?: string | null,"busca"?: unknown,"categoria"?: string,"created_at"?: string,"created_by"?: string | null,"definicao"?: string,"exemplo"?: string | null,"id"?: string,"sigla"?: string | null,"tenant_id"?: string,"termo"?: string,"termo_en"?: string | null,"termo_zh"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"ver_tambem"?: (string)[] | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "glossario_termo_artigo_id_fkey"
      columns: ["artigo_id"]
isOneToOne: false
      referencedRelation: "conhecimento_artigo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "glossario_termo_tenant_id_fkey"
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
                },"icms_uf": {
                  Row: {
                    "aliquota_interestadual_importado_pct": number,"aliquota_interna_pct": number,"base_legal": string | null,"conferido_em": string | null,"created_at": string,"created_by": string | null,"fcp_pct": number,"fonte_url": string | null,"id": string,"uf_id": string,"updated_at": string,"updated_by": string | null,"vigencia_fim": string | null,"vigencia_inicio": string
                  }
                  ComputedFields: never
                  Insert: {
                    "aliquota_interestadual_importado_pct"?: number,"aliquota_interna_pct": number,"base_legal"?: string | null,"conferido_em"?: string | null,"created_at"?: string,"created_by"?: string | null,"fcp_pct"?: number,"fonte_url"?: string | null,"id"?: string,"uf_id": string,"updated_at"?: string,"updated_by"?: string | null,"vigencia_fim"?: string | null,"vigencia_inicio": string
                  }
                  Update: {
                    "aliquota_interestadual_importado_pct"?: number,"aliquota_interna_pct"?: number,"base_legal"?: string | null,"conferido_em"?: string | null,"created_at"?: string,"created_by"?: string | null,"fcp_pct"?: number,"fonte_url"?: string | null,"id"?: string,"uf_id"?: string,"updated_at"?: string,"updated_by"?: string | null,"vigencia_fim"?: string | null,"vigencia_inicio"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_icms_uf_uf"
      columns: ["uf_id"]
isOneToOne: false
      referencedRelation: "uf"
      referencedColumns: ["id"]
    }
                  ]
                },"importacao_arquivo": {
                  Row: {
                    "alvo_importador_id": string | null,"anexo_id": string,"concluido_em": string | null,"created_at": string,"created_by": string | null,"enviado_por": string,"execucao_id": string | null,"fonte_id": string,"hash_arquivo": string,"id": string,"layout_id": string | null,"linhas_com_erro": number | null,"linhas_duplicadas": number | null,"linhas_ok": number | null,"linhas_total": number | null,"nome_arquivo": string,"periodo_fim": string | null,"periodo_inicio": string | null,"status": string,"tenant_id": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "alvo_importador_id"?: string | null,"anexo_id": string,"concluido_em"?: string | null,"created_at"?: string,"created_by"?: string | null,"enviado_por": string,"execucao_id"?: string | null,"fonte_id": string,"hash_arquivo": string,"id"?: string,"layout_id"?: string | null,"linhas_com_erro"?: number | null,"linhas_duplicadas"?: number | null,"linhas_ok"?: number | null,"linhas_total"?: number | null,"nome_arquivo": string,"periodo_fim"?: string | null,"periodo_inicio"?: string | null,"status"?: string,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "alvo_importador_id"?: string | null,"anexo_id"?: string,"concluido_em"?: string | null,"created_at"?: string,"created_by"?: string | null,"enviado_por"?: string,"execucao_id"?: string | null,"fonte_id"?: string,"hash_arquivo"?: string,"id"?: string,"layout_id"?: string | null,"linhas_com_erro"?: number | null,"linhas_duplicadas"?: number | null,"linhas_ok"?: number | null,"linhas_total"?: number | null,"nome_arquivo"?: string,"periodo_fim"?: string | null,"periodo_inicio"?: string | null,"status"?: string,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "importacao_arquivo_alvo_importador_id_fkey"
      columns: ["alvo_importador_id"]
isOneToOne: false
      referencedRelation: "importador_nacional"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "importacao_arquivo_alvo_importador_id_fkey"
      columns: ["alvo_importador_id"]
isOneToOne: false
      referencedRelation: "vw_importador_resumo"
      referencedColumns: ["importador_id"]
    },{
      foreignKeyName: "importacao_arquivo_anexo_id_fkey"
      columns: ["anexo_id"]
isOneToOne: false
      referencedRelation: "anexo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "importacao_arquivo_execucao_id_fkey"
      columns: ["execucao_id"]
isOneToOne: false
      referencedRelation: "fonte_execucao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "importacao_arquivo_fonte_id_fkey"
      columns: ["fonte_id"]
isOneToOne: false
      referencedRelation: "fonte_dados"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "importacao_arquivo_layout_id_fkey"
      columns: ["layout_id"]
isOneToOne: false
      referencedRelation: "layout_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "importacao_arquivo_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"importacao_arquivo_erro": {
                  Row: {
                    "coluna": string | null,"created_at": string,"created_by": string | null,"id": string,"importacao_id": string,"linha": number,"mensagem": string,"tenant_id": string,"updated_at": string,"updated_by": string | null,"valor": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "coluna"?: string | null,"created_at"?: string,"created_by"?: string | null,"id"?: string,"importacao_id": string,"linha": number,"mensagem": string,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null,"valor"?: string | null
                  }
                  Update: {
                    "coluna"?: string | null,"created_at"?: string,"created_by"?: string | null,"id"?: string,"importacao_id"?: string,"linha"?: number,"mensagem"?: string,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null,"valor"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "importacao_arquivo_erro_importacao_id_fkey"
      columns: ["importacao_id"]
isOneToOne: false
      referencedRelation: "importacao_arquivo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "importacao_arquivo_erro_tenant_id_fkey"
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
                },"incoterm": {
                  Row: {
                    "ativo": boolean,"codigo": string,"created_at": string,"created_by": string | null,"desembaraco_exportacao": string,"frete_por_conta": string,"id": string,"nome": string,"ordem": number | null,"orientacao_md": string | null,"recomendado": boolean,"responsabilidades": NonNullable<Json>,"seguro_por_conta": string,"so_aquaviario": boolean,"transferencia_risco": string,"updated_at": string,"updated_by": string | null,"versao": string
                  }
                  ComputedFields: never
                  Insert: {
                    "ativo"?: boolean,"codigo": string,"created_at"?: string,"created_by"?: string | null,"desembaraco_exportacao": string,"frete_por_conta": string,"id"?: string,"nome": string,"ordem"?: number | null,"orientacao_md"?: string | null,"recomendado"?: boolean,"responsabilidades"?: NonNullable<Json>,"seguro_por_conta"?: string,"so_aquaviario"?: boolean,"transferencia_risco": string,"updated_at"?: string,"updated_by"?: string | null,"versao"?: string
                  }
                  Update: {
                    "ativo"?: boolean,"codigo"?: string,"created_at"?: string,"created_by"?: string | null,"desembaraco_exportacao"?: string,"frete_por_conta"?: string,"id"?: string,"nome"?: string,"ordem"?: number | null,"orientacao_md"?: string | null,"recomendado"?: boolean,"responsabilidades"?: NonNullable<Json>,"seguro_por_conta"?: string,"so_aquaviario"?: boolean,"transferencia_risco"?: string,"updated_at"?: string,"updated_by"?: string | null,"versao"?: string
                  }
                  Relationships: [
                    
                  ]
                },"indice_frete": {
                  Row: {
                    "codigo": string,"created_at": string,"created_by": string | null,"data": string,"fonte_id": string | null,"id": string,"rota": string | null,"tenant_id": string,"unidade": string,"updated_at": string,"updated_by": string | null,"valor": number
                  }
                  ComputedFields: never
                  Insert: {
                    "codigo": string,"created_at"?: string,"created_by"?: string | null,"data": string,"fonte_id"?: string | null,"id"?: string,"rota"?: string | null,"tenant_id": string,"unidade": string,"updated_at"?: string,"updated_by"?: string | null,"valor": number
                  }
                  Update: {
                    "codigo"?: string,"created_at"?: string,"created_by"?: string | null,"data"?: string,"fonte_id"?: string | null,"id"?: string,"rota"?: string | null,"tenant_id"?: string,"unidade"?: string,"updated_at"?: string,"updated_by"?: string | null,"valor"?: number
                  }
                  Relationships: [
                    {
      foreignKeyName: "indice_frete_fonte_id_fkey"
      columns: ["fonte_id"]
isOneToOne: false
      referencedRelation: "fonte_dados"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "indice_frete_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"inspecao": {
                  Row: {
                    "acao_corretiva_md": string | null,"aceite_maior": number | null,"aceite_menor": number | null,"aql_critico": number | null,"aql_maior": number | null,"aql_menor": number | null,"aql_nivel_inspecao": string | null,"cancelado_em": string | null,"cancelado_por": string | null,"codigo": string,"created_at": string,"created_by": string | null,"custo": number | null,"data_agendada": string | null,"data_realizada": string | null,"decidido_em": string | null,"decidido_por": string | null,"defeitos_criticos": number | null,"defeitos_maiores": number | null,"defeitos_menores": number | null,"excecao_agendamento_md": string | null,"fornecedor_id": string,"id": string,"libera_embarque": boolean | null,"local": string | null,"moeda_id": string | null,"motivo_cancelamento": string | null,"parceiro_id": string | null,"parecer_md": string | null,"pct_embalado": number | null,"pct_produzido": number | null,"pedido_id": string | null,"processo_id": string | null,"reinspecao_de_id": string | null,"relatorio_anexo_id": string | null,"status": string,"tamanho_amostra": number | null,"tamanho_lote": number | null,"tenant_id": string,"tipo": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "acao_corretiva_md"?: string | null,"aceite_maior"?: number | null,"aceite_menor"?: number | null,"aql_critico"?: number | null,"aql_maior"?: number | null,"aql_menor"?: number | null,"aql_nivel_inspecao"?: string | null,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"codigo": string,"created_at"?: string,"created_by"?: string | null,"custo"?: number | null,"data_agendada"?: string | null,"data_realizada"?: string | null,"decidido_em"?: string | null,"decidido_por"?: string | null,"defeitos_criticos"?: number | null,"defeitos_maiores"?: number | null,"defeitos_menores"?: number | null,"excecao_agendamento_md"?: string | null,"fornecedor_id": string,"id"?: string,"libera_embarque"?: boolean | null,"local"?: string | null,"moeda_id"?: string | null,"motivo_cancelamento"?: string | null,"parceiro_id"?: string | null,"parecer_md"?: string | null,"pct_embalado"?: number | null,"pct_produzido"?: number | null,"pedido_id"?: string | null,"processo_id"?: string | null,"reinspecao_de_id"?: string | null,"relatorio_anexo_id"?: string | null,"status"?: string,"tamanho_amostra"?: number | null,"tamanho_lote"?: number | null,"tenant_id": string,"tipo": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "acao_corretiva_md"?: string | null,"aceite_maior"?: number | null,"aceite_menor"?: number | null,"aql_critico"?: number | null,"aql_maior"?: number | null,"aql_menor"?: number | null,"aql_nivel_inspecao"?: string | null,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"codigo"?: string,"created_at"?: string,"created_by"?: string | null,"custo"?: number | null,"data_agendada"?: string | null,"data_realizada"?: string | null,"decidido_em"?: string | null,"decidido_por"?: string | null,"defeitos_criticos"?: number | null,"defeitos_maiores"?: number | null,"defeitos_menores"?: number | null,"excecao_agendamento_md"?: string | null,"fornecedor_id"?: string,"id"?: string,"libera_embarque"?: boolean | null,"local"?: string | null,"moeda_id"?: string | null,"motivo_cancelamento"?: string | null,"parceiro_id"?: string | null,"parecer_md"?: string | null,"pct_embalado"?: number | null,"pct_produzido"?: number | null,"pedido_id"?: string | null,"processo_id"?: string | null,"reinspecao_de_id"?: string | null,"relatorio_anexo_id"?: string | null,"status"?: string,"tamanho_amostra"?: number | null,"tamanho_lote"?: number | null,"tenant_id"?: string,"tipo"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_inspecao_pedido_id"
      columns: ["pedido_id"]
isOneToOne: false
      referencedRelation: "pedido_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fk_inspecao_processo_id"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "inspecao_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "inspecao_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "inspecao_moeda_id_fkey"
      columns: ["moeda_id"]
isOneToOne: false
      referencedRelation: "moeda"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "inspecao_parceiro_id_fkey"
      columns: ["parceiro_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "inspecao_reinspecao_de_id_fkey"
      columns: ["reinspecao_de_id"]
isOneToOne: false
      referencedRelation: "inspecao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "inspecao_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"inspecao_item": {
                  Row: {
                    "cancelado_em": string | null,"cancelado_por": string | null,"created_at": string,"created_by": string | null,"criterio": string,"encontrado": string | null,"especificado": string | null,"foto_anexo_id": string | null,"gravidade": string | null,"grupo": string | null,"id": string,"inspecao_id": string,"motivo_cancelamento": string | null,"ordem": number,"resultado": string,"tenant_id": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "cancelado_em"?: string | null,"cancelado_por"?: string | null,"created_at"?: string,"created_by"?: string | null,"criterio": string,"encontrado"?: string | null,"especificado"?: string | null,"foto_anexo_id"?: string | null,"gravidade"?: string | null,"grupo"?: string | null,"id"?: string,"inspecao_id": string,"motivo_cancelamento"?: string | null,"ordem": number,"resultado"?: string,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "cancelado_em"?: string | null,"cancelado_por"?: string | null,"created_at"?: string,"created_by"?: string | null,"criterio"?: string,"encontrado"?: string | null,"especificado"?: string | null,"foto_anexo_id"?: string | null,"gravidade"?: string | null,"grupo"?: string | null,"id"?: string,"inspecao_id"?: string,"motivo_cancelamento"?: string | null,"ordem"?: number,"resultado"?: string,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "inspecao_item_inspecao_id_fkey"
      columns: ["inspecao_id"]
isOneToOne: false
      referencedRelation: "inspecao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "inspecao_item_tenant_id_fkey"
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
                    {
      foreignKeyName: "fk_integracao_chamada_log_execucao_id"
      columns: ["execucao_id"]
isOneToOne: false
      referencedRelation: "fonte_execucao"
      referencedColumns: ["id"]
    }
                  ]
                },"interacao_fornecedor": {
                  Row: {
                    "assunto": string | null,"canal": string,"cancelado_em": string | null,"cancelado_por": string | null,"compromisso_assumido": string | null,"contato_id": string | null,"created_at": string,"created_by": string | null,"direcao": string,"entidade_id": string | null,"entidade_tipo": string | null,"fornecedor_id": string,"id": string,"motivo_cancelamento": string | null,"ocorrida_em": string,"proxima_acao": string | null,"proxima_acao_em": string | null,"proxima_acao_feita_em": string | null,"resumo": string,"tenant_id": string,"texto": string | null,"updated_at": string,"updated_by": string | null,"usuario_id": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "assunto"?: string | null,"canal": string,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"compromisso_assumido"?: string | null,"contato_id"?: string | null,"created_at"?: string,"created_by"?: string | null,"direcao": string,"entidade_id"?: string | null,"entidade_tipo"?: string | null,"fornecedor_id": string,"id"?: string,"motivo_cancelamento"?: string | null,"ocorrida_em"?: string,"proxima_acao"?: string | null,"proxima_acao_em"?: string | null,"proxima_acao_feita_em"?: string | null,"resumo": string,"tenant_id": string,"texto"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"usuario_id"?: string | null
                  }
                  Update: {
                    "assunto"?: string | null,"canal"?: string,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"compromisso_assumido"?: string | null,"contato_id"?: string | null,"created_at"?: string,"created_by"?: string | null,"direcao"?: string,"entidade_id"?: string | null,"entidade_tipo"?: string | null,"fornecedor_id"?: string,"id"?: string,"motivo_cancelamento"?: string | null,"ocorrida_em"?: string,"proxima_acao"?: string | null,"proxima_acao_em"?: string | null,"proxima_acao_feita_em"?: string | null,"resumo"?: string,"tenant_id"?: string,"texto"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"usuario_id"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "interacao_fornecedor_contato_id_fkey"
      columns: ["contato_id"]
isOneToOne: false
      referencedRelation: "fornecedor_contato"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "interacao_fornecedor_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "interacao_fornecedor_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "interacao_fornecedor_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"kanban_etapa": {
                  Row: {
                    "aplica_modais": (string)[],"aplica_modalidades": (string)[],"artigo_id": string | null,"ativo": boolean,"codigo": string,"cor": string | null,"created_at": string,"created_by": string | null,"id": string,"limite_wip": number | null,"macrofase": string,"marco_entrada_codigo": string | null,"marco_saida_codigo": string | null,"nome": string,"nome_curto": string | null,"ordem": number,"orientacao_md": string | null,"sistema": boolean,"sla_critico_dias": number | null,"sla_dias": number | null,"sla_origem": string,"tenant_id": string,"terminal": boolean,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "aplica_modais"?: (string)[],"aplica_modalidades"?: (string)[],"artigo_id"?: string | null,"ativo"?: boolean,"codigo": string,"cor"?: string | null,"created_at"?: string,"created_by"?: string | null,"id"?: string,"limite_wip"?: number | null,"macrofase": string,"marco_entrada_codigo"?: string | null,"marco_saida_codigo"?: string | null,"nome": string,"nome_curto"?: string | null,"ordem": number,"orientacao_md"?: string | null,"sistema"?: boolean,"sla_critico_dias"?: number | null,"sla_dias"?: number | null,"sla_origem"?: string,"tenant_id": string,"terminal"?: boolean,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "aplica_modais"?: (string)[],"aplica_modalidades"?: (string)[],"artigo_id"?: string | null,"ativo"?: boolean,"codigo"?: string,"cor"?: string | null,"created_at"?: string,"created_by"?: string | null,"id"?: string,"limite_wip"?: number | null,"macrofase"?: string,"marco_entrada_codigo"?: string | null,"marco_saida_codigo"?: string | null,"nome"?: string,"nome_curto"?: string | null,"ordem"?: number,"orientacao_md"?: string | null,"sistema"?: boolean,"sla_critico_dias"?: number | null,"sla_dias"?: number | null,"sla_origem"?: string,"tenant_id"?: string,"terminal"?: boolean,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_kanban_etapa_artigo_id"
      columns: ["artigo_id"]
isOneToOne: false
      referencedRelation: "conhecimento_artigo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "kanban_etapa_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"kanban_etapa_item_modelo": {
                  Row: {
                    "ajuda_md": string | null,"aplica_modais": (string)[],"aplica_modalidades": (string)[],"ativo": boolean,"campo_referencia": string | null,"codigo": string,"condicao": string | null,"created_at": string,"created_by": string | null,"documento_tipo_id": string | null,"etapa_id": string,"id": string,"obrigatorio": boolean,"ordem": number,"papel_responsavel": string | null,"prazo_dias_na_etapa": number | null,"risco_catalogo_id": string | null,"tenant_id": string,"tipo": string,"titulo": string,"updated_at": string,"updated_by": string | null,"verificacao_modelo_id": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "ajuda_md"?: string | null,"aplica_modais"?: (string)[],"aplica_modalidades"?: (string)[],"ativo"?: boolean,"campo_referencia"?: string | null,"codigo": string,"condicao"?: string | null,"created_at"?: string,"created_by"?: string | null,"documento_tipo_id"?: string | null,"etapa_id": string,"id"?: string,"obrigatorio"?: boolean,"ordem": number,"papel_responsavel"?: string | null,"prazo_dias_na_etapa"?: number | null,"risco_catalogo_id"?: string | null,"tenant_id": string,"tipo"?: string,"titulo": string,"updated_at"?: string,"updated_by"?: string | null,"verificacao_modelo_id"?: string | null
                  }
                  Update: {
                    "ajuda_md"?: string | null,"aplica_modais"?: (string)[],"aplica_modalidades"?: (string)[],"ativo"?: boolean,"campo_referencia"?: string | null,"codigo"?: string,"condicao"?: string | null,"created_at"?: string,"created_by"?: string | null,"documento_tipo_id"?: string | null,"etapa_id"?: string,"id"?: string,"obrigatorio"?: boolean,"ordem"?: number,"papel_responsavel"?: string | null,"prazo_dias_na_etapa"?: number | null,"risco_catalogo_id"?: string | null,"tenant_id"?: string,"tipo"?: string,"titulo"?: string,"updated_at"?: string,"updated_by"?: string | null,"verificacao_modelo_id"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_kanban_etapa_item_modelo_risco_catalogo_id"
      columns: ["risco_catalogo_id"]
isOneToOne: false
      referencedRelation: "risco_catalogo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "kanban_etapa_item_modelo_documento_tipo_id_fkey"
      columns: ["documento_tipo_id"]
isOneToOne: false
      referencedRelation: "documento_tipo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "kanban_etapa_item_modelo_etapa_id_fkey"
      columns: ["etapa_id"]
isOneToOne: false
      referencedRelation: "kanban_etapa"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "kanban_etapa_item_modelo_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "kanban_etapa_item_modelo_verificacao_modelo_id_fkey"
      columns: ["verificacao_modelo_id"]
isOneToOne: false
      referencedRelation: "verificacao_modelo"
      referencedColumns: ["id"]
    }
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
                },"licao_aprendida": {
                  Row: {
                    "categoria": string,"created_at": string,"created_by": string | null,"fornecedor_id": string | null,"id": string,"kanban_item_modelo_id": string | null,"o_que_aconteceu_md": string,"o_que_fazer_diferente_md": string,"ocorrencia_id": string | null,"processo_id": string | null,"registrada_por": string,"tenant_id": string,"updated_at": string,"updated_by": string | null,"virou_item_de_checklist": boolean
                  }
                  ComputedFields: never
                  Insert: {
                    "categoria": string,"created_at"?: string,"created_by"?: string | null,"fornecedor_id"?: string | null,"id"?: string,"kanban_item_modelo_id"?: string | null,"o_que_aconteceu_md": string,"o_que_fazer_diferente_md": string,"ocorrencia_id"?: string | null,"processo_id"?: string | null,"registrada_por": string,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null,"virou_item_de_checklist"?: boolean
                  }
                  Update: {
                    "categoria"?: string,"created_at"?: string,"created_by"?: string | null,"fornecedor_id"?: string | null,"id"?: string,"kanban_item_modelo_id"?: string | null,"o_que_aconteceu_md"?: string,"o_que_fazer_diferente_md"?: string,"ocorrencia_id"?: string | null,"processo_id"?: string | null,"registrada_por"?: string,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null,"virou_item_de_checklist"?: boolean
                  }
                  Relationships: [
                    {
      foreignKeyName: "licao_aprendida_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "licao_aprendida_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "licao_aprendida_kanban_item_modelo_id_fkey"
      columns: ["kanban_item_modelo_id"]
isOneToOne: false
      referencedRelation: "kanban_etapa_item_modelo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "licao_aprendida_ocorrencia_id_fkey"
      columns: ["ocorrencia_id"]
isOneToOne: false
      referencedRelation: "ocorrencia"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "licao_aprendida_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "licao_aprendida_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"licenca": {
                  Row: {
                    "anexo_id": string | null,"bloqueia_embarque": boolean,"created_at": string,"created_by": string | null,"custo_brl": number | null,"deferida_em": string | null,"exigencia_md": string | null,"id": string,"ncm_exigencia_id": string | null,"numero": string | null,"orgao_id": string,"processo_id": string,"processo_item_id": string | null,"responsavel_parceiro_id": string | null,"solicitada_em": string | null,"status": string,"tenant_id": string,"tipo": string,"updated_at": string,"updated_by": string | null,"valida_ate": string | null,"valida_para_embarque_ate": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "anexo_id"?: string | null,"bloqueia_embarque"?: boolean,"created_at"?: string,"created_by"?: string | null,"custo_brl"?: number | null,"deferida_em"?: string | null,"exigencia_md"?: string | null,"id"?: string,"ncm_exigencia_id"?: string | null,"numero"?: string | null,"orgao_id": string,"processo_id": string,"processo_item_id"?: string | null,"responsavel_parceiro_id"?: string | null,"solicitada_em"?: string | null,"status"?: string,"tenant_id": string,"tipo": string,"updated_at"?: string,"updated_by"?: string | null,"valida_ate"?: string | null,"valida_para_embarque_ate"?: string | null
                  }
                  Update: {
                    "anexo_id"?: string | null,"bloqueia_embarque"?: boolean,"created_at"?: string,"created_by"?: string | null,"custo_brl"?: number | null,"deferida_em"?: string | null,"exigencia_md"?: string | null,"id"?: string,"ncm_exigencia_id"?: string | null,"numero"?: string | null,"orgao_id"?: string,"processo_id"?: string,"processo_item_id"?: string | null,"responsavel_parceiro_id"?: string | null,"solicitada_em"?: string | null,"status"?: string,"tenant_id"?: string,"tipo"?: string,"updated_at"?: string,"updated_by"?: string | null,"valida_ate"?: string | null,"valida_para_embarque_ate"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "licenca_anexo_id_fkey"
      columns: ["anexo_id"]
isOneToOne: false
      referencedRelation: "anexo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "licenca_ncm_exigencia_id_fkey"
      columns: ["ncm_exigencia_id"]
isOneToOne: false
      referencedRelation: "ncm_exigencia"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "licenca_orgao_id_fkey"
      columns: ["orgao_id"]
isOneToOne: false
      referencedRelation: "orgao_anuente"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "licenca_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "licenca_processo_item_id_fkey"
      columns: ["processo_item_id"]
isOneToOne: false
      referencedRelation: "processo_item"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "licenca_responsavel_parceiro_id_fkey"
      columns: ["responsavel_parceiro_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "licenca_tenant_id_fkey"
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
                },"lista_sourcing": {
                  Row: {
                    "anexo_id": string | null,"cancelado_em": string | null,"cancelado_por": string | null,"coletada_em": string,"created_at": string,"created_by": string | null,"criterios_md": string | null,"id": string,"limites_md": string | null,"motivo_cancelamento": string | null,"nome": string,"plataforma": Database["public"]['Enums']["plataforma_fornecedor"],"produto_buscado": string,"produto_id": string | null,"responsavel_id": string | null,"tenant_id": string,"total_coletado": number | null,"total_na_fonte": number | null,"updated_at": string,"updated_by": string | null,"url_busca": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "anexo_id"?: string | null,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"coletada_em": string,"created_at"?: string,"created_by"?: string | null,"criterios_md"?: string | null,"id"?: string,"limites_md"?: string | null,"motivo_cancelamento"?: string | null,"nome": string,"plataforma": Database["public"]['Enums']["plataforma_fornecedor"],"produto_buscado": string,"produto_id"?: string | null,"responsavel_id"?: string | null,"tenant_id": string,"total_coletado"?: number | null,"total_na_fonte"?: number | null,"updated_at"?: string,"updated_by"?: string | null,"url_busca"?: string | null
                  }
                  Update: {
                    "anexo_id"?: string | null,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"coletada_em"?: string,"created_at"?: string,"created_by"?: string | null,"criterios_md"?: string | null,"id"?: string,"limites_md"?: string | null,"motivo_cancelamento"?: string | null,"nome"?: string,"plataforma"?: Database["public"]['Enums']["plataforma_fornecedor"],"produto_buscado"?: string,"produto_id"?: string | null,"responsavel_id"?: string | null,"tenant_id"?: string,"total_coletado"?: number | null,"total_na_fonte"?: number | null,"updated_at"?: string,"updated_by"?: string | null,"url_busca"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "lista_sourcing_produto_id_fkey"
      columns: ["produto_id"]
isOneToOne: false
      referencedRelation: "produto"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "lista_sourcing_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"lista_sourcing_item": {
                  Row: {
                    "anos_plataforma": number | null,"area_m2": number | null,"auditora": string | null,"cancelado_em": string | null,"cancelado_por": string | null,"created_at": string,"created_by": string | null,"exemplos": NonNullable<Json>,"fornecedor_id": string | null,"funcionarios": number | null,"id": string,"lista_id": string,"menor_moq": number | null,"menor_preco_usd": number | null,"motivo": string | null,"motivo_cancelamento": string | null,"nome_bruto": string,"posicao": number | null,"selos": (string)[],"status": string,"tem_trading_no_nome": boolean,"tempo_resposta_h": number | null,"tenant_id": string,"updated_at": string,"updated_by": string | null,"url_perfil": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "anos_plataforma"?: number | null,"area_m2"?: number | null,"auditora"?: string | null,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"created_at"?: string,"created_by"?: string | null,"exemplos"?: NonNullable<Json>,"fornecedor_id"?: string | null,"funcionarios"?: number | null,"id"?: string,"lista_id": string,"menor_moq"?: number | null,"menor_preco_usd"?: number | null,"motivo"?: string | null,"motivo_cancelamento"?: string | null,"nome_bruto": string,"posicao"?: number | null,"selos"?: (string)[],"status"?: string,"tem_trading_no_nome"?: boolean,"tempo_resposta_h"?: number | null,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null,"url_perfil"?: string | null
                  }
                  Update: {
                    "anos_plataforma"?: number | null,"area_m2"?: number | null,"auditora"?: string | null,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"created_at"?: string,"created_by"?: string | null,"exemplos"?: NonNullable<Json>,"fornecedor_id"?: string | null,"funcionarios"?: number | null,"id"?: string,"lista_id"?: string,"menor_moq"?: number | null,"menor_preco_usd"?: number | null,"motivo"?: string | null,"motivo_cancelamento"?: string | null,"nome_bruto"?: string,"posicao"?: number | null,"selos"?: (string)[],"status"?: string,"tem_trading_no_nome"?: boolean,"tempo_resposta_h"?: number | null,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null,"url_perfil"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "lista_sourcing_item_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "lista_sourcing_item_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "lista_sourcing_item_lista_id_fkey"
      columns: ["lista_id"]
isOneToOne: false
      referencedRelation: "lista_sourcing"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "lista_sourcing_item_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"local_logistico": {
                  Row: {
                    "ativo": boolean,"cidade": string | null,"codigo_recinto": string | null,"codigo_urf": string | null,"created_at": string,"created_by": string | null,"id": string,"latitude": number | null,"longitude": number | null,"nome": string,"nome_alternativos": (string)[],"observacao": string | null,"operador": string | null,"pai_id": string | null,"pais_id": string,"recebe_asia_direto": boolean | null,"site": string | null,"tipo": string,"uf_id": string | null,"unlocode": string | null,"updated_at": string,"updated_by": string | null,"url_programacao_navios": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "ativo"?: boolean,"cidade"?: string | null,"codigo_recinto"?: string | null,"codigo_urf"?: string | null,"created_at"?: string,"created_by"?: string | null,"id"?: string,"latitude"?: number | null,"longitude"?: number | null,"nome": string,"nome_alternativos"?: (string)[],"observacao"?: string | null,"operador"?: string | null,"pai_id"?: string | null,"pais_id": string,"recebe_asia_direto"?: boolean | null,"site"?: string | null,"tipo": string,"uf_id"?: string | null,"unlocode"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"url_programacao_navios"?: string | null
                  }
                  Update: {
                    "ativo"?: boolean,"cidade"?: string | null,"codigo_recinto"?: string | null,"codigo_urf"?: string | null,"created_at"?: string,"created_by"?: string | null,"id"?: string,"latitude"?: number | null,"longitude"?: number | null,"nome"?: string,"nome_alternativos"?: (string)[],"observacao"?: string | null,"operador"?: string | null,"pai_id"?: string | null,"pais_id"?: string,"recebe_asia_direto"?: boolean | null,"site"?: string | null,"tipo"?: string,"uf_id"?: string | null,"unlocode"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"url_programacao_navios"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_local_logistico_pai"
      columns: ["pai_id"]
isOneToOne: false
      referencedRelation: "local_logistico"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fk_local_logistico_pais"
      columns: ["pais_id"]
isOneToOne: false
      referencedRelation: "pais"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fk_local_logistico_uf"
      columns: ["uf_id"]
isOneToOne: false
      referencedRelation: "uf"
      referencedColumns: ["id"]
    }
                  ]
                },"marca_etapa_migration": {
                  Row: {
                    "criada_em": string,"etapa": string,"fase": string,"marca": string,"tenant_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "criada_em"?: string,"etapa": string,"fase": string,"marca": string,"tenant_id": string
                  }
                  Update: {
                    "criada_em"?: string,"etapa"?: string,"fase"?: string,"marca"?: string,"tenant_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "marca_etapa_migration_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"marco_tipo": {
                  Row: {
                    "aplica_modais": (string)[],"codigo": string,"created_at": string,"created_by": string | null,"etapa_codigo": string,"evento_rastreio_codigo": string | null,"id": string,"nome": string,"nome_en": string,"obrigatorio": boolean,"ordem": number,"tenant_id": string,"updated_at": string,"updated_by": string | null,"vem_do_rastreio": boolean
                  }
                  ComputedFields: never
                  Insert: {
                    "aplica_modais"?: (string)[],"codigo": string,"created_at"?: string,"created_by"?: string | null,"etapa_codigo": string,"evento_rastreio_codigo"?: string | null,"id"?: string,"nome": string,"nome_en": string,"obrigatorio"?: boolean,"ordem": number,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null,"vem_do_rastreio"?: boolean
                  }
                  Update: {
                    "aplica_modais"?: (string)[],"codigo"?: string,"created_at"?: string,"created_by"?: string | null,"etapa_codigo"?: string,"evento_rastreio_codigo"?: string | null,"id"?: string,"nome"?: string,"nome_en"?: string,"obrigatorio"?: boolean,"ordem"?: number,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null,"vem_do_rastreio"?: boolean
                  }
                  Relationships: [
                    {
      foreignKeyName: "marco_tipo_tenant_id_fkey"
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
                },"medida_defesa_comercial": {
                  Row: {
                    "ativo": boolean,"ato_normativo": string,"conferido_em": string | null,"created_at": string,"created_by": string | null,"excecoes": NonNullable<Json>,"fonte_url": string | null,"id": string,"ncm_prefixo": string,"pais_origem_id": string,"produto_descricao": string,"tipo": string,"tipo_direito": string,"unidade": string,"updated_at": string,"updated_by": string | null,"valor": number,"vigencia_fim": string | null,"vigencia_inicio": string
                  }
                  ComputedFields: never
                  Insert: {
                    "ativo"?: boolean,"ato_normativo": string,"conferido_em"?: string | null,"created_at"?: string,"created_by"?: string | null,"excecoes"?: NonNullable<Json>,"fonte_url"?: string | null,"id"?: string,"ncm_prefixo": string,"pais_origem_id": string,"produto_descricao": string,"tipo": string,"tipo_direito": string,"unidade": string,"updated_at"?: string,"updated_by"?: string | null,"valor": number,"vigencia_fim"?: string | null,"vigencia_inicio": string
                  }
                  Update: {
                    "ativo"?: boolean,"ato_normativo"?: string,"conferido_em"?: string | null,"created_at"?: string,"created_by"?: string | null,"excecoes"?: NonNullable<Json>,"fonte_url"?: string | null,"id"?: string,"ncm_prefixo"?: string,"pais_origem_id"?: string,"produto_descricao"?: string,"tipo"?: string,"tipo_direito"?: string,"unidade"?: string,"updated_at"?: string,"updated_by"?: string | null,"valor"?: number,"vigencia_fim"?: string | null,"vigencia_inicio"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_medida_defesa_pais"
      columns: ["pais_origem_id"]
isOneToOne: false
      referencedRelation: "pais"
      referencedColumns: ["id"]
    }
                  ]
                },"modelo_mensagem": {
                  Row: {
                    "assunto": string | null,"ativo": boolean,"cancelado_em": string | null,"cancelado_por": string | null,"codigo": string,"corpo": string,"created_at": string,"created_by": string | null,"finalidade": string,"id": string,"idioma": string,"motivo_cancelamento": string | null,"nome": string,"orientacao_md": string | null,"tenant_id": string,"updated_at": string,"updated_by": string | null,"variaveis": (string)[]
                  }
                  ComputedFields: never
                  Insert: {
                    "assunto"?: string | null,"ativo"?: boolean,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"codigo": string,"corpo": string,"created_at"?: string,"created_by"?: string | null,"finalidade": string,"id"?: string,"idioma": string,"motivo_cancelamento"?: string | null,"nome": string,"orientacao_md"?: string | null,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null,"variaveis"?: (string)[]
                  }
                  Update: {
                    "assunto"?: string | null,"ativo"?: boolean,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"codigo"?: string,"corpo"?: string,"created_at"?: string,"created_by"?: string | null,"finalidade"?: string,"id"?: string,"idioma"?: string,"motivo_cancelamento"?: string | null,"nome"?: string,"orientacao_md"?: string | null,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null,"variaveis"?: (string)[]
                  }
                  Relationships: [
                    {
      foreignKeyName: "modelo_mensagem_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"moeda": {
                  Row: {
                    "ativo": boolean,"casas_decimais": number,"codigo": string,"codigo_bcb": string | null,"created_at": string,"created_by": string | null,"id": string,"nome": string,"simbolo": string | null,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "ativo"?: boolean,"casas_decimais"?: number,"codigo": string,"codigo_bcb"?: string | null,"created_at"?: string,"created_by"?: string | null,"id"?: string,"nome": string,"simbolo"?: string | null,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "ativo"?: boolean,"casas_decimais"?: number,"codigo"?: string,"codigo_bcb"?: string | null,"created_at"?: string,"created_by"?: string | null,"id"?: string,"nome"?: string,"simbolo"?: string | null,"updated_at"?: string,"updated_by"?: string | null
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
                },"ncm": {
                  Row: {
                    "ativo": boolean,"busca": unknown,"capitulo": string,"codigo": string,"created_at": string,"created_by": string | null,"descricao": string,"descricao_completa": string | null,"gifts_ncm_id": string | null,"id": string,"posicao": string,"subposicao": string,"unidade_estatistica": string | null,"updated_at": string,"updated_by": string | null,"vigencia_fim": string | null,"vigencia_inicio": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "ativo"?: boolean,"busca"?: unknown,"capitulo": string,"codigo": string,"created_at"?: string,"created_by"?: string | null,"descricao": string,"descricao_completa"?: string | null,"gifts_ncm_id"?: string | null,"id"?: string,"posicao": string,"subposicao": string,"unidade_estatistica"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"vigencia_fim"?: string | null,"vigencia_inicio"?: string | null
                  }
                  Update: {
                    "ativo"?: boolean,"busca"?: unknown,"capitulo"?: string,"codigo"?: string,"created_at"?: string,"created_by"?: string | null,"descricao"?: string,"descricao_completa"?: string | null,"gifts_ncm_id"?: string | null,"id"?: string,"posicao"?: string,"subposicao"?: string,"unidade_estatistica"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"vigencia_fim"?: string | null,"vigencia_inicio"?: string | null
                  }
                  Relationships: [
                    
                  ]
                },"ncm_aliquota": {
                  Row: {
                    "aliquota_pct": number | null,"conferido_em": string | null,"created_at": string,"created_by": string | null,"ex_codigo": string | null,"fonte": string,"fonte_url": string | null,"id": string,"ncm_id": string,"tipo": string,"tributo_id": string,"unidade_especifica": string | null,"updated_at": string,"updated_by": string | null,"valor_especifico": number | null,"vigencia_fim": string | null,"vigencia_inicio": string
                  }
                  ComputedFields: never
                  Insert: {
                    "aliquota_pct"?: number | null,"conferido_em"?: string | null,"created_at"?: string,"created_by"?: string | null,"ex_codigo"?: string | null,"fonte": string,"fonte_url"?: string | null,"id"?: string,"ncm_id": string,"tipo"?: string,"tributo_id": string,"unidade_especifica"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"valor_especifico"?: number | null,"vigencia_fim"?: string | null,"vigencia_inicio": string
                  }
                  Update: {
                    "aliquota_pct"?: number | null,"conferido_em"?: string | null,"created_at"?: string,"created_by"?: string | null,"ex_codigo"?: string | null,"fonte"?: string,"fonte_url"?: string | null,"id"?: string,"ncm_id"?: string,"tipo"?: string,"tributo_id"?: string,"unidade_especifica"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"valor_especifico"?: number | null,"vigencia_fim"?: string | null,"vigencia_inicio"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_ncm_aliquota_ncm"
      columns: ["ncm_id"]
isOneToOne: false
      referencedRelation: "ncm"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fk_ncm_aliquota_tributo"
      columns: ["tributo_id"]
isOneToOne: false
      referencedRelation: "tributo"
      referencedColumns: ["id"]
    }
                  ]
                },"ncm_exigencia": {
                  Row: {
                    "base_legal": string | null,"bloqueia_embarque": boolean,"condicao": string | null,"conferido_em": string | null,"created_at": string,"created_by": string | null,"custo_tipico_brl": number | null,"descricao": string,"fonte_url": string | null,"id": string,"momento": string,"ncm_prefixo": string,"orgao_id": string,"prazo_tipico_dias": number | null,"tipo": string,"updated_at": string,"updated_by": string | null,"vigencia_fim": string | null,"vigencia_inicio": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "base_legal"?: string | null,"bloqueia_embarque"?: boolean,"condicao"?: string | null,"conferido_em"?: string | null,"created_at"?: string,"created_by"?: string | null,"custo_tipico_brl"?: number | null,"descricao": string,"fonte_url"?: string | null,"id"?: string,"momento": string,"ncm_prefixo": string,"orgao_id": string,"prazo_tipico_dias"?: number | null,"tipo": string,"updated_at"?: string,"updated_by"?: string | null,"vigencia_fim"?: string | null,"vigencia_inicio"?: string | null
                  }
                  Update: {
                    "base_legal"?: string | null,"bloqueia_embarque"?: boolean,"condicao"?: string | null,"conferido_em"?: string | null,"created_at"?: string,"created_by"?: string | null,"custo_tipico_brl"?: number | null,"descricao"?: string,"fonte_url"?: string | null,"id"?: string,"momento"?: string,"ncm_prefixo"?: string,"orgao_id"?: string,"prazo_tipico_dias"?: number | null,"tipo"?: string,"updated_at"?: string,"updated_by"?: string | null,"vigencia_fim"?: string | null,"vigencia_inicio"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_ncm_exigencia_orgao"
      columns: ["orgao_id"]
isOneToOne: false
      referencedRelation: "orgao_anuente"
      referencedColumns: ["id"]
    }
                  ]
                },"nota_fiscal": {
                  Row: {
                    "cfop": string | null,"chave_acesso": string | null,"conferida": boolean,"created_at": string,"created_by": string | null,"data_emissao": string,"destinatario_cnpj": string | null,"divergencias_md": string | null,"emitente_cnpj": string,"emitente_nome": string | null,"finance_documento_id": string | null,"id": string,"numero": string,"pdf_anexo_id": string | null,"processo_id": string,"serie": string | null,"tenant_id": string,"tipo": string,"updated_at": string,"updated_by": string | null,"valor_icms": number | null,"valor_ipi": number | null,"valor_produtos": number | null,"valor_total": number,"xml_anexo_id": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "cfop"?: string | null,"chave_acesso"?: string | null,"conferida"?: boolean,"created_at"?: string,"created_by"?: string | null,"data_emissao": string,"destinatario_cnpj"?: string | null,"divergencias_md"?: string | null,"emitente_cnpj": string,"emitente_nome"?: string | null,"finance_documento_id"?: string | null,"id"?: string,"numero": string,"pdf_anexo_id"?: string | null,"processo_id": string,"serie"?: string | null,"tenant_id": string,"tipo": string,"updated_at"?: string,"updated_by"?: string | null,"valor_icms"?: number | null,"valor_ipi"?: number | null,"valor_produtos"?: number | null,"valor_total": number,"xml_anexo_id"?: string | null
                  }
                  Update: {
                    "cfop"?: string | null,"chave_acesso"?: string | null,"conferida"?: boolean,"created_at"?: string,"created_by"?: string | null,"data_emissao"?: string,"destinatario_cnpj"?: string | null,"divergencias_md"?: string | null,"emitente_cnpj"?: string,"emitente_nome"?: string | null,"finance_documento_id"?: string | null,"id"?: string,"numero"?: string,"pdf_anexo_id"?: string | null,"processo_id"?: string,"serie"?: string | null,"tenant_id"?: string,"tipo"?: string,"updated_at"?: string,"updated_by"?: string | null,"valor_icms"?: number | null,"valor_ipi"?: number | null,"valor_produtos"?: number | null,"valor_total"?: number,"xml_anexo_id"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "nota_fiscal_pdf_anexo_id_fkey"
      columns: ["pdf_anexo_id"]
isOneToOne: false
      referencedRelation: "anexo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "nota_fiscal_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "nota_fiscal_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "nota_fiscal_xml_anexo_id_fkey"
      columns: ["xml_anexo_id"]
isOneToOne: false
      referencedRelation: "anexo"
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
                },"numerario": {
                  Row: {
                    "aprovado_em": string | null,"aprovado_por": string | null,"codigo": string,"comprovante_anexo_id": string | null,"created_at": string,"created_by": string | null,"diferenca_pct": number | null,"finance_conta_pagar_id": string | null,"id": string,"observacao": string | null,"pago_em": string | null,"parceiro_id": string,"previsao_itens": NonNullable<Json>,"processo_id": string,"solicitado_em": string,"status": string,"tenant_id": string,"updated_at": string,"updated_by": string | null,"valor_estimado_sistema": number | null,"valor_pago": number | null,"valor_solicitado": number,"vencimento": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "aprovado_em"?: string | null,"aprovado_por"?: string | null,"codigo": string,"comprovante_anexo_id"?: string | null,"created_at"?: string,"created_by"?: string | null,"diferenca_pct"?: never,"finance_conta_pagar_id"?: string | null,"id"?: string,"observacao"?: string | null,"pago_em"?: string | null,"parceiro_id": string,"previsao_itens"?: NonNullable<Json>,"processo_id": string,"solicitado_em": string,"status"?: string,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null,"valor_estimado_sistema"?: number | null,"valor_pago"?: number | null,"valor_solicitado": number,"vencimento"?: string | null
                  }
                  Update: {
                    "aprovado_em"?: string | null,"aprovado_por"?: string | null,"codigo"?: string,"comprovante_anexo_id"?: string | null,"created_at"?: string,"created_by"?: string | null,"diferenca_pct"?: never,"finance_conta_pagar_id"?: string | null,"id"?: string,"observacao"?: string | null,"pago_em"?: string | null,"parceiro_id"?: string,"previsao_itens"?: NonNullable<Json>,"processo_id"?: string,"solicitado_em"?: string,"status"?: string,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null,"valor_estimado_sistema"?: number | null,"valor_pago"?: number | null,"valor_solicitado"?: number,"vencimento"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "numerario_comprovante_anexo_id_fkey"
      columns: ["comprovante_anexo_id"]
isOneToOne: false
      referencedRelation: "anexo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "numerario_parceiro_id_fkey"
      columns: ["parceiro_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "numerario_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "numerario_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"ocorrencia": {
                  Row: {
                    "aberta_em": string,"causa_raiz": string | null,"codigo": string,"created_at": string,"created_by": string | null,"descricao_md": string | null,"detectada_por": string,"embarque_id": string | null,"encerrada_em": string | null,"id": string,"impacto_custo_brl": number | null,"impacto_dias": number | null,"parceiro_id": string | null,"plano_acao_md": string | null,"prazo_solucao": string | null,"processo_id": string,"responsavel_id": string | null,"risco_catalogo_id": string | null,"severidade": string,"solucao_md": string | null,"status": string,"tenant_id": string,"tipo": string,"titulo": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "aberta_em"?: string,"causa_raiz"?: string | null,"codigo": string,"created_at"?: string,"created_by"?: string | null,"descricao_md"?: string | null,"detectada_por"?: string,"embarque_id"?: string | null,"encerrada_em"?: string | null,"id"?: string,"impacto_custo_brl"?: number | null,"impacto_dias"?: number | null,"parceiro_id"?: string | null,"plano_acao_md"?: string | null,"prazo_solucao"?: string | null,"processo_id": string,"responsavel_id"?: string | null,"risco_catalogo_id"?: string | null,"severidade"?: string,"solucao_md"?: string | null,"status"?: string,"tenant_id": string,"tipo": string,"titulo": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "aberta_em"?: string,"causa_raiz"?: string | null,"codigo"?: string,"created_at"?: string,"created_by"?: string | null,"descricao_md"?: string | null,"detectada_por"?: string,"embarque_id"?: string | null,"encerrada_em"?: string | null,"id"?: string,"impacto_custo_brl"?: number | null,"impacto_dias"?: number | null,"parceiro_id"?: string | null,"plano_acao_md"?: string | null,"prazo_solucao"?: string | null,"processo_id"?: string,"responsavel_id"?: string | null,"risco_catalogo_id"?: string | null,"severidade"?: string,"solucao_md"?: string | null,"status"?: string,"tenant_id"?: string,"tipo"?: string,"titulo"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_ocorrencia_embarque_id"
      columns: ["embarque_id"]
isOneToOne: false
      referencedRelation: "embarque"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fk_ocorrencia_risco_catalogo_id"
      columns: ["risco_catalogo_id"]
isOneToOne: false
      referencedRelation: "risco_catalogo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "ocorrencia_parceiro_id_fkey"
      columns: ["parceiro_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "ocorrencia_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "ocorrencia_tenant_id_fkey"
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
                },"orgao_anuente": {
                  Row: {
                    "ativo": boolean,"created_at": string,"created_by": string | null,"id": string,"nome": string,"orientacao_md": string | null,"sigla": string,"sistema_licenca": string | null,"site": string | null,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "ativo"?: boolean,"created_at"?: string,"created_by"?: string | null,"id"?: string,"nome": string,"orientacao_md"?: string | null,"sigla": string,"sistema_licenca"?: string | null,"site"?: string | null,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "ativo"?: boolean,"created_at"?: string,"created_by"?: string | null,"id"?: string,"nome"?: string,"orientacao_md"?: string | null,"sigla"?: string,"sistema_licenca"?: string | null,"site"?: string | null,"updated_at"?: string,"updated_by"?: string | null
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
                },"pagamento_exterior": {
                  Row: {
                    "codigo": string,"condicao_cumprida": boolean,"condicao_evidencia_id": string | null,"confirmado_em": string | null,"conta_conferida_no_envio_em": string | null,"contrato_cambio_id": string | null,"dado_bancario_id": string | null,"embarque_id": string | null,"evento_solicitacao_id": string | null,"finance_conta_pagar_id": string | null,"fornecedor_id": string | null,"gatilho": string | null,"id": string,"liberado_em": string | null,"liberado_por": string | null,"modalidade": string,"moeda_id": string,"observacao": string | null,"pago_em": string | null,"parceiro_id": string | null,"pedido_id": string | null,"percentual": number | null,"processo_id": string | null,"segundo_aprovado_em": string | null,"segundo_aprovador_id": string | null,"status": string,"swift_anexo_id": string | null,"tenant_id": string,"tipo": string,"valor": number,"valor_base_invoice": number | null,"vencimento_previsto": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "codigo": string,"condicao_cumprida"?: boolean,"condicao_evidencia_id"?: string | null,"confirmado_em"?: string | null,"conta_conferida_no_envio_em"?: string | null,"contrato_cambio_id"?: string | null,"dado_bancario_id"?: string | null,"embarque_id"?: string | null,"evento_solicitacao_id"?: string | null,"finance_conta_pagar_id"?: string | null,"fornecedor_id"?: string | null,"gatilho"?: string | null,"id"?: string,"liberado_em"?: string | null,"liberado_por"?: string | null,"modalidade"?: string,"moeda_id": string,"observacao"?: string | null,"pago_em"?: string | null,"parceiro_id"?: string | null,"pedido_id"?: string | null,"percentual"?: number | null,"processo_id"?: string | null,"segundo_aprovado_em"?: string | null,"segundo_aprovador_id"?: string | null,"status"?: string,"swift_anexo_id"?: string | null,"tenant_id": string,"tipo": string,"valor": number,"valor_base_invoice"?: number | null,"vencimento_previsto"?: string | null
                  }
                  Update: {
                    "codigo"?: string,"condicao_cumprida"?: boolean,"condicao_evidencia_id"?: string | null,"confirmado_em"?: string | null,"conta_conferida_no_envio_em"?: string | null,"contrato_cambio_id"?: string | null,"dado_bancario_id"?: string | null,"embarque_id"?: string | null,"evento_solicitacao_id"?: string | null,"finance_conta_pagar_id"?: string | null,"fornecedor_id"?: string | null,"gatilho"?: string | null,"id"?: string,"liberado_em"?: string | null,"liberado_por"?: string | null,"modalidade"?: string,"moeda_id"?: string,"observacao"?: string | null,"pago_em"?: string | null,"parceiro_id"?: string | null,"pedido_id"?: string | null,"percentual"?: number | null,"processo_id"?: string | null,"segundo_aprovado_em"?: string | null,"segundo_aprovador_id"?: string | null,"status"?: string,"swift_anexo_id"?: string | null,"tenant_id"?: string,"tipo"?: string,"valor"?: number,"valor_base_invoice"?: number | null,"vencimento_previsto"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_pagamento_exterior_contrato_cambio_id"
      columns: ["contrato_cambio_id"]
isOneToOne: false
      referencedRelation: "contrato_cambio"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "pagamento_exterior_condicao_evidencia_id_fkey"
      columns: ["condicao_evidencia_id"]
isOneToOne: false
      referencedRelation: "processo_documento"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "pagamento_exterior_contrato_cambio_id_fkey"
      columns: ["contrato_cambio_id"]
isOneToOne: false
      referencedRelation: "contrato_cambio"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "pagamento_exterior_dado_bancario_id_fkey"
      columns: ["dado_bancario_id"]
isOneToOne: false
      referencedRelation: "fornecedor_dado_bancario"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "pagamento_exterior_embarque_id_fkey"
      columns: ["embarque_id"]
isOneToOne: false
      referencedRelation: "embarque"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "pagamento_exterior_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "pagamento_exterior_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "pagamento_exterior_moeda_id_fkey"
      columns: ["moeda_id"]
isOneToOne: false
      referencedRelation: "moeda"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "pagamento_exterior_parceiro_id_fkey"
      columns: ["parceiro_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "pagamento_exterior_pedido_id_fkey"
      columns: ["pedido_id"]
isOneToOne: false
      referencedRelation: "pedido_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "pagamento_exterior_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "pagamento_exterior_swift_anexo_id_fkey"
      columns: ["swift_anexo_id"]
isOneToOne: false
      referencedRelation: "anexo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "pagamento_exterior_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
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
                },"parametro_fiscal": {
                  Row: {
                    "base_legal": string,"chave": string,"conferido_em": string | null,"conferido_por": string | null,"created_at": string,"created_by": string | null,"fonte_url": string | null,"id": string,"observacao": string | null,"unidade": string | null,"updated_at": string,"updated_by": string | null,"valor_json": Json | null,"valor_numero": number | null,"vigencia_fim": string | null,"vigencia_inicio": string
                  }
                  ComputedFields: never
                  Insert: {
                    "base_legal": string,"chave": string,"conferido_em"?: string | null,"conferido_por"?: string | null,"created_at"?: string,"created_by"?: string | null,"fonte_url"?: string | null,"id"?: string,"observacao"?: string | null,"unidade"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"valor_json"?: Json | null,"valor_numero"?: number | null,"vigencia_fim"?: string | null,"vigencia_inicio": string
                  }
                  Update: {
                    "base_legal"?: string,"chave"?: string,"conferido_em"?: string | null,"conferido_por"?: string | null,"created_at"?: string,"created_by"?: string | null,"fonte_url"?: string | null,"id"?: string,"observacao"?: string | null,"unidade"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"valor_json"?: Json | null,"valor_numero"?: number | null,"vigencia_fim"?: string | null,"vigencia_inicio"?: string
                  }
                  Relationships: [
                    
                  ]
                },"parceiro": {
                  Row: {
                    "atende_locais": (string)[],"ativo": boolean,"cancelado_em": string | null,"cancelado_por": string | null,"cidade": string | null,"cnpj": string | null,"condicoes_md": string | null,"created_at": string,"created_by": string | null,"documento": string | null,"endereco": string | null,"iata": string | null,"id": string,"motivo_cancelamento": string | null,"nome_fantasia": string | null,"nota": number | null,"observacao": string | null,"pais_id": string | null,"prefixos_conteiner": (string)[],"razao_social": string,"scac": string | null,"singu_fornecedor_id": string | null,"singu_transportadora_id": string | null,"site": string | null,"tenant_id": string,"tipo": string,"uf_id": string | null,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "atende_locais"?: (string)[],"ativo"?: boolean,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"cidade"?: string | null,"cnpj"?: string | null,"condicoes_md"?: string | null,"created_at"?: string,"created_by"?: string | null,"documento"?: string | null,"endereco"?: string | null,"iata"?: string | null,"id"?: string,"motivo_cancelamento"?: string | null,"nome_fantasia"?: string | null,"nota"?: number | null,"observacao"?: string | null,"pais_id"?: string | null,"prefixos_conteiner"?: (string)[],"razao_social": string,"scac"?: string | null,"singu_fornecedor_id"?: string | null,"singu_transportadora_id"?: string | null,"site"?: string | null,"tenant_id": string,"tipo": string,"uf_id"?: string | null,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "atende_locais"?: (string)[],"ativo"?: boolean,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"cidade"?: string | null,"cnpj"?: string | null,"condicoes_md"?: string | null,"created_at"?: string,"created_by"?: string | null,"documento"?: string | null,"endereco"?: string | null,"iata"?: string | null,"id"?: string,"motivo_cancelamento"?: string | null,"nome_fantasia"?: string | null,"nota"?: number | null,"observacao"?: string | null,"pais_id"?: string | null,"prefixos_conteiner"?: (string)[],"razao_social"?: string,"scac"?: string | null,"singu_fornecedor_id"?: string | null,"singu_transportadora_id"?: string | null,"site"?: string | null,"tenant_id"?: string,"tipo"?: string,"uf_id"?: string | null,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "parceiro_pais_id_fkey"
      columns: ["pais_id"]
isOneToOne: false
      referencedRelation: "pais"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "parceiro_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "parceiro_uf_id_fkey"
      columns: ["uf_id"]
isOneToOne: false
      referencedRelation: "uf"
      referencedColumns: ["id"]
    }
                  ]
                },"parceiro_avaliacao": {
                  Row: {
                    "avaliado_por": string,"cancelado_em": string | null,"cancelado_por": string | null,"comentario": string | null,"created_at": string,"created_by": string | null,"id": string,"motivo_cancelamento": string | null,"nota_comunicacao": number | null,"nota_custo": number | null,"nota_prazo": number | null,"nota_qualidade": number | null,"parceiro_id": string,"processo_id": string | null,"tenant_id": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "avaliado_por"?: string,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"comentario"?: string | null,"created_at"?: string,"created_by"?: string | null,"id"?: string,"motivo_cancelamento"?: string | null,"nota_comunicacao"?: number | null,"nota_custo"?: number | null,"nota_prazo"?: number | null,"nota_qualidade"?: number | null,"parceiro_id": string,"processo_id"?: string | null,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "avaliado_por"?: string,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"comentario"?: string | null,"created_at"?: string,"created_by"?: string | null,"id"?: string,"motivo_cancelamento"?: string | null,"nota_comunicacao"?: number | null,"nota_custo"?: number | null,"nota_prazo"?: number | null,"nota_qualidade"?: number | null,"parceiro_id"?: string,"processo_id"?: string | null,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_parceiro_avaliacao_processo_id"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "parceiro_avaliacao_parceiro_id_fkey"
      columns: ["parceiro_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "parceiro_avaliacao_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"parceiro_contato": {
                  Row: {
                    "ativo": boolean,"cancelado_em": string | null,"cancelado_por": string | null,"cargo": string | null,"created_at": string,"created_by": string | null,"email": string | null,"id": string,"idioma": string,"motivo_cancelamento": string | null,"nome": string,"papeis_alerta": (string)[],"parceiro_id": string,"principal": boolean,"recebe_alertas": boolean,"telefone": string | null,"tenant_id": string,"updated_at": string,"updated_by": string | null,"whatsapp": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "ativo"?: boolean,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"cargo"?: string | null,"created_at"?: string,"created_by"?: string | null,"email"?: string | null,"id"?: string,"idioma"?: string,"motivo_cancelamento"?: string | null,"nome": string,"papeis_alerta"?: (string)[],"parceiro_id": string,"principal"?: boolean,"recebe_alertas"?: boolean,"telefone"?: string | null,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null,"whatsapp"?: string | null
                  }
                  Update: {
                    "ativo"?: boolean,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"cargo"?: string | null,"created_at"?: string,"created_by"?: string | null,"email"?: string | null,"id"?: string,"idioma"?: string,"motivo_cancelamento"?: string | null,"nome"?: string,"papeis_alerta"?: (string)[],"parceiro_id"?: string,"principal"?: boolean,"recebe_alertas"?: boolean,"telefone"?: string | null,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null,"whatsapp"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "parceiro_contato_parceiro_id_fkey"
      columns: ["parceiro_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "parceiro_contato_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"parceiro_tabela_preco": {
                  Row: {
                    "anexo_id": string | null,"base": string,"cancelado_em": string | null,"cancelado_por": string | null,"condicao": string | null,"created_at": string,"created_by": string | null,"custo_categoria_id": string | null,"id": string,"maximo": number | null,"minimo": number | null,"moeda_id": string,"motivo_cancelamento": string | null,"parceiro_id": string,"servico": string,"tenant_id": string,"updated_at": string,"updated_by": string | null,"valor": number,"vigencia_fim": string | null,"vigencia_inicio": string
                  }
                  ComputedFields: never
                  Insert: {
                    "anexo_id"?: string | null,"base": string,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"condicao"?: string | null,"created_at"?: string,"created_by"?: string | null,"custo_categoria_id"?: string | null,"id"?: string,"maximo"?: number | null,"minimo"?: number | null,"moeda_id": string,"motivo_cancelamento"?: string | null,"parceiro_id": string,"servico": string,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null,"valor": number,"vigencia_fim"?: string | null,"vigencia_inicio": string
                  }
                  Update: {
                    "anexo_id"?: string | null,"base"?: string,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"condicao"?: string | null,"created_at"?: string,"created_by"?: string | null,"custo_categoria_id"?: string | null,"id"?: string,"maximo"?: number | null,"minimo"?: number | null,"moeda_id"?: string,"motivo_cancelamento"?: string | null,"parceiro_id"?: string,"servico"?: string,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null,"valor"?: number,"vigencia_fim"?: string | null,"vigencia_inicio"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "parceiro_tabela_preco_custo_categoria_id_fkey"
      columns: ["custo_categoria_id"]
isOneToOne: false
      referencedRelation: "custo_categoria"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "parceiro_tabela_preco_moeda_id_fkey"
      columns: ["moeda_id"]
isOneToOne: false
      referencedRelation: "moeda"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "parceiro_tabela_preco_parceiro_id_fkey"
      columns: ["parceiro_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "parceiro_tabela_preco_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"pedido_exterior": {
                  Row: {
                    "amostra_de_ouro_id": string | null,"codigo": string,"contato_id": string | null,"contrato_id": string | null,"cotacao_id": string | null,"created_at": string,"created_by": string | null,"data_carga_pronta_atual": string | null,"data_carga_pronta_prometida": string | null,"data_pedido": string,"data_proforma": string | null,"dias_apos_bl": number | null,"embalagem_md": string | null,"empresa_id": string,"exige_inspecao": boolean,"fornecedor_id": string,"gatilho_saldo": string,"gatilho_sinal": string,"id": string,"incoterm_id": string,"local_incoterm": string | null,"marcacao_caixas_md": string | null,"moeda_id": string,"multa_atraso_pct_dia": number | null,"numero_proforma": string | null,"observacao_md": string | null,"pct_sinal": number,"prazo_producao_dias": number | null,"prazo_reclamacao_dias": number | null,"proforma_conferida": boolean,"proforma_divergencias_md": string | null,"status": string,"supply_pedido_compra_id": string | null,"tenant_id": string,"tolerancia_quantidade_pct": number | null,"updated_at": string,"updated_by": string | null,"valor_total": number
                  }
                  ComputedFields: never
                  Insert: {
                    "amostra_de_ouro_id"?: string | null,"codigo": string,"contato_id"?: string | null,"contrato_id"?: string | null,"cotacao_id"?: string | null,"created_at"?: string,"created_by"?: string | null,"data_carga_pronta_atual"?: string | null,"data_carga_pronta_prometida"?: string | null,"data_pedido": string,"data_proforma"?: string | null,"dias_apos_bl"?: number | null,"embalagem_md"?: string | null,"empresa_id": string,"exige_inspecao"?: boolean,"fornecedor_id": string,"gatilho_saldo"?: string,"gatilho_sinal"?: string,"id"?: string,"incoterm_id": string,"local_incoterm"?: string | null,"marcacao_caixas_md"?: string | null,"moeda_id": string,"multa_atraso_pct_dia"?: number | null,"numero_proforma"?: string | null,"observacao_md"?: string | null,"pct_sinal"?: number,"prazo_producao_dias"?: number | null,"prazo_reclamacao_dias"?: number | null,"proforma_conferida"?: boolean,"proforma_divergencias_md"?: string | null,"status"?: string,"supply_pedido_compra_id"?: string | null,"tenant_id": string,"tolerancia_quantidade_pct"?: number | null,"updated_at"?: string,"updated_by"?: string | null,"valor_total": number
                  }
                  Update: {
                    "amostra_de_ouro_id"?: string | null,"codigo"?: string,"contato_id"?: string | null,"contrato_id"?: string | null,"cotacao_id"?: string | null,"created_at"?: string,"created_by"?: string | null,"data_carga_pronta_atual"?: string | null,"data_carga_pronta_prometida"?: string | null,"data_pedido"?: string,"data_proforma"?: string | null,"dias_apos_bl"?: number | null,"embalagem_md"?: string | null,"empresa_id"?: string,"exige_inspecao"?: boolean,"fornecedor_id"?: string,"gatilho_saldo"?: string,"gatilho_sinal"?: string,"id"?: string,"incoterm_id"?: string,"local_incoterm"?: string | null,"marcacao_caixas_md"?: string | null,"moeda_id"?: string,"multa_atraso_pct_dia"?: number | null,"numero_proforma"?: string | null,"observacao_md"?: string | null,"pct_sinal"?: number,"prazo_producao_dias"?: number | null,"prazo_reclamacao_dias"?: number | null,"proforma_conferida"?: boolean,"proforma_divergencias_md"?: string | null,"status"?: string,"supply_pedido_compra_id"?: string | null,"tenant_id"?: string,"tolerancia_quantidade_pct"?: number | null,"updated_at"?: string,"updated_by"?: string | null,"valor_total"?: number
                  }
                  Relationships: [
                    {
      foreignKeyName: "pedido_exterior_amostra_de_ouro_id_fkey"
      columns: ["amostra_de_ouro_id"]
isOneToOne: false
      referencedRelation: "amostra"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "pedido_exterior_contato_id_fkey"
      columns: ["contato_id"]
isOneToOne: false
      referencedRelation: "fornecedor_contato"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "pedido_exterior_contrato_id_fkey"
      columns: ["contrato_id"]
isOneToOne: false
      referencedRelation: "contrato_fornecedor"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "pedido_exterior_cotacao_id_fkey"
      columns: ["cotacao_id"]
isOneToOne: false
      referencedRelation: "cotacao_fornecedor"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "pedido_exterior_empresa_id_fkey"
      columns: ["empresa_id"]
isOneToOne: false
      referencedRelation: "empresa"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "pedido_exterior_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "pedido_exterior_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "pedido_exterior_incoterm_id_fkey"
      columns: ["incoterm_id"]
isOneToOne: false
      referencedRelation: "incoterm"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "pedido_exterior_moeda_id_fkey"
      columns: ["moeda_id"]
isOneToOne: false
      referencedRelation: "moeda"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "pedido_exterior_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"pedido_item": {
                  Row: {
                    "caixa_cbm": number | null,"caixa_peso_bruto_kg": number | null,"created_at": string,"created_by": string | null,"descricao": string,"descricao_en": string,"especificacao_md": string | null,"hs_fornecedor": string | null,"id": string,"ncm_id": string | null,"ordem": number,"pedido_id": string,"personalizacao_md": string | null,"peso_liquido_unit_kg": number | null,"preco_unitario": number,"produto_id": string | null,"quantidade": number,"quantidade_alocada": number,"quantidade_recebida": number,"referencia_fornecedor": string | null,"tenant_id": string,"unidade_id": string,"unidades_por_caixa": number | null,"updated_at": string,"updated_by": string | null,"valor_total": number | null
                  }
                  ComputedFields: never
                  Insert: {
                    "caixa_cbm"?: number | null,"caixa_peso_bruto_kg"?: number | null,"created_at"?: string,"created_by"?: string | null,"descricao": string,"descricao_en": string,"especificacao_md"?: string | null,"hs_fornecedor"?: string | null,"id"?: string,"ncm_id"?: string | null,"ordem": number,"pedido_id": string,"personalizacao_md"?: string | null,"peso_liquido_unit_kg"?: number | null,"preco_unitario": number,"produto_id"?: string | null,"quantidade": number,"quantidade_alocada"?: number,"quantidade_recebida"?: number,"referencia_fornecedor"?: string | null,"tenant_id": string,"unidade_id": string,"unidades_por_caixa"?: number | null,"updated_at"?: string,"updated_by"?: string | null,"valor_total"?: never
                  }
                  Update: {
                    "caixa_cbm"?: number | null,"caixa_peso_bruto_kg"?: number | null,"created_at"?: string,"created_by"?: string | null,"descricao"?: string,"descricao_en"?: string,"especificacao_md"?: string | null,"hs_fornecedor"?: string | null,"id"?: string,"ncm_id"?: string | null,"ordem"?: number,"pedido_id"?: string,"personalizacao_md"?: string | null,"peso_liquido_unit_kg"?: number | null,"preco_unitario"?: number,"produto_id"?: string | null,"quantidade"?: number,"quantidade_alocada"?: number,"quantidade_recebida"?: number,"referencia_fornecedor"?: string | null,"tenant_id"?: string,"unidade_id"?: string,"unidades_por_caixa"?: number | null,"updated_at"?: string,"updated_by"?: string | null,"valor_total"?: never
                  }
                  Relationships: [
                    {
      foreignKeyName: "pedido_item_ncm_id_fkey"
      columns: ["ncm_id"]
isOneToOne: false
      referencedRelation: "ncm"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "pedido_item_pedido_id_fkey"
      columns: ["pedido_id"]
isOneToOne: false
      referencedRelation: "pedido_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "pedido_item_produto_id_fkey"
      columns: ["produto_id"]
isOneToOne: false
      referencedRelation: "produto"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "pedido_item_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "pedido_item_unidade_id_fkey"
      columns: ["unidade_id"]
isOneToOne: false
      referencedRelation: "unidade_medida"
      referencedColumns: ["id"]
    }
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
                },"plano_importacao": {
                  Row: {
                    "ano": number,"data_limite_pedido": string | null,"data_necessidade": string | null,"descricao": string | null,"empresa_id": string,"id": string,"mes": number,"prazo_total_dias": number | null,"processo_id": string | null,"produto_id": string | null,"quantidade": number | null,"rfq_id": string | null,"status": string,"tenant_id": string,"valor_usd_estimado": number | null,"verba_brl": number | null
                  }
                  ComputedFields: never
                  Insert: {
                    "ano": number,"data_limite_pedido"?: never,"data_necessidade"?: string | null,"descricao"?: string | null,"empresa_id": string,"id"?: string,"mes": number,"prazo_total_dias"?: number | null,"processo_id"?: string | null,"produto_id"?: string | null,"quantidade"?: number | null,"rfq_id"?: string | null,"status"?: string,"tenant_id": string,"valor_usd_estimado"?: number | null,"verba_brl"?: number | null
                  }
                  Update: {
                    "ano"?: number,"data_limite_pedido"?: never,"data_necessidade"?: string | null,"descricao"?: string | null,"empresa_id"?: string,"id"?: string,"mes"?: number,"prazo_total_dias"?: number | null,"processo_id"?: string | null,"produto_id"?: string | null,"quantidade"?: number | null,"rfq_id"?: string | null,"status"?: string,"tenant_id"?: string,"valor_usd_estimado"?: number | null,"verba_brl"?: number | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "plano_importacao_empresa_id_fkey"
      columns: ["empresa_id"]
isOneToOne: false
      referencedRelation: "empresa"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "plano_importacao_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "plano_importacao_produto_id_fkey"
      columns: ["produto_id"]
isOneToOne: false
      referencedRelation: "produto"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "plano_importacao_rfq_id_fkey"
      columns: ["rfq_id"]
isOneToOne: false
      referencedRelation: "rfq"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "plano_importacao_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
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
                },"prestacao_contas": {
                  Row: {
                    "anexo_id": string | null,"conferida_em": string | null,"conferida_por": string | null,"contestacao_md": string | null,"created_at": string,"created_by": string | null,"id": string,"numerario_id": string,"processo_id": string,"recebida_em": string,"saldo": number | null,"saldo_liquidado_em": string | null,"status": string,"tenant_id": string,"total_adiantado": number,"total_despesas": number,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "anexo_id"?: string | null,"conferida_em"?: string | null,"conferida_por"?: string | null,"contestacao_md"?: string | null,"created_at"?: string,"created_by"?: string | null,"id"?: string,"numerario_id": string,"processo_id": string,"recebida_em": string,"saldo"?: never,"saldo_liquidado_em"?: string | null,"status"?: string,"tenant_id": string,"total_adiantado": number,"total_despesas": number,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "anexo_id"?: string | null,"conferida_em"?: string | null,"conferida_por"?: string | null,"contestacao_md"?: string | null,"created_at"?: string,"created_by"?: string | null,"id"?: string,"numerario_id"?: string,"processo_id"?: string,"recebida_em"?: string,"saldo"?: never,"saldo_liquidado_em"?: string | null,"status"?: string,"tenant_id"?: string,"total_adiantado"?: number,"total_despesas"?: number,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "prestacao_contas_anexo_id_fkey"
      columns: ["anexo_id"]
isOneToOne: false
      referencedRelation: "anexo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "prestacao_contas_numerario_id_fkey"
      columns: ["numerario_id"]
isOneToOne: true
      referencedRelation: "numerario"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "prestacao_contas_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "prestacao_contas_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"processo_checklist_item": {
                  Row: {
                    "anexo_id": string | null,"codigo": string | null,"created_at": string,"created_by": string | null,"documento_id": string | null,"etapa_id": string,"feito_em": string | null,"feito_por": string | null,"id": string,"modelo_item_id": string | null,"motivo_dispensa": string | null,"obrigatorio": boolean,"observacao": string | null,"ordem": number,"papel_responsavel": string | null,"prazo": string | null,"processo_id": string,"responsavel_id": string | null,"status": string,"tenant_id": string,"tipo": string,"titulo": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "anexo_id"?: string | null,"codigo"?: string | null,"created_at"?: string,"created_by"?: string | null,"documento_id"?: string | null,"etapa_id": string,"feito_em"?: string | null,"feito_por"?: string | null,"id"?: string,"modelo_item_id"?: string | null,"motivo_dispensa"?: string | null,"obrigatorio"?: boolean,"observacao"?: string | null,"ordem": number,"papel_responsavel"?: string | null,"prazo"?: string | null,"processo_id": string,"responsavel_id"?: string | null,"status"?: string,"tenant_id": string,"tipo": string,"titulo": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "anexo_id"?: string | null,"codigo"?: string | null,"created_at"?: string,"created_by"?: string | null,"documento_id"?: string | null,"etapa_id"?: string,"feito_em"?: string | null,"feito_por"?: string | null,"id"?: string,"modelo_item_id"?: string | null,"motivo_dispensa"?: string | null,"obrigatorio"?: boolean,"observacao"?: string | null,"ordem"?: number,"papel_responsavel"?: string | null,"prazo"?: string | null,"processo_id"?: string,"responsavel_id"?: string | null,"status"?: string,"tenant_id"?: string,"tipo"?: string,"titulo"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_processo_checklist_item_documento_id"
      columns: ["documento_id"]
isOneToOne: false
      referencedRelation: "processo_documento"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_checklist_item_anexo_id_fkey"
      columns: ["anexo_id"]
isOneToOne: false
      referencedRelation: "anexo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_checklist_item_etapa_id_fkey"
      columns: ["etapa_id"]
isOneToOne: false
      referencedRelation: "kanban_etapa"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_checklist_item_modelo_item_id_fkey"
      columns: ["modelo_item_id"]
isOneToOne: false
      referencedRelation: "kanban_etapa_item_modelo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_checklist_item_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_checklist_item_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"processo_documento": {
                  Row: {
                    "anexo_id": string | null,"conferido_em": string | null,"conferido_por": string | null,"created_at": string,"created_by": string | null,"dados_extraidos": Json | null,"data_emissao": string | null,"divergencias": NonNullable<Json>,"documento_tipo_id": string,"embarque_id": string | null,"emitido_por": string | null,"extraido_por": string | null,"id": string,"numero": string | null,"observacao": string | null,"original_recebido": boolean,"original_recebido_em": string | null,"pedido_id": string | null,"prazo": string | null,"processo_id": string,"situacao": string,"tenant_id": string,"updated_at": string,"updated_by": string | null,"versao": number
                  }
                  ComputedFields: never
                  Insert: {
                    "anexo_id"?: string | null,"conferido_em"?: string | null,"conferido_por"?: string | null,"created_at"?: string,"created_by"?: string | null,"dados_extraidos"?: Json | null,"data_emissao"?: string | null,"divergencias"?: NonNullable<Json>,"documento_tipo_id": string,"embarque_id"?: string | null,"emitido_por"?: string | null,"extraido_por"?: string | null,"id"?: string,"numero"?: string | null,"observacao"?: string | null,"original_recebido"?: boolean,"original_recebido_em"?: string | null,"pedido_id"?: string | null,"prazo"?: string | null,"processo_id": string,"situacao"?: string,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null,"versao"?: number
                  }
                  Update: {
                    "anexo_id"?: string | null,"conferido_em"?: string | null,"conferido_por"?: string | null,"created_at"?: string,"created_by"?: string | null,"dados_extraidos"?: Json | null,"data_emissao"?: string | null,"divergencias"?: NonNullable<Json>,"documento_tipo_id"?: string,"embarque_id"?: string | null,"emitido_por"?: string | null,"extraido_por"?: string | null,"id"?: string,"numero"?: string | null,"observacao"?: string | null,"original_recebido"?: boolean,"original_recebido_em"?: string | null,"pedido_id"?: string | null,"prazo"?: string | null,"processo_id"?: string,"situacao"?: string,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null,"versao"?: number
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_processo_documento_embarque_id"
      columns: ["embarque_id"]
isOneToOne: false
      referencedRelation: "embarque"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_documento_anexo_id_fkey"
      columns: ["anexo_id"]
isOneToOne: false
      referencedRelation: "anexo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_documento_documento_tipo_id_fkey"
      columns: ["documento_tipo_id"]
isOneToOne: false
      referencedRelation: "documento_tipo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_documento_pedido_id_fkey"
      columns: ["pedido_id"]
isOneToOne: false
      referencedRelation: "pedido_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_documento_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_documento_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"processo_etapa_historico": {
                  Row: {
                    "created_at": string,"created_by": string | null,"de_etapa_id": string | null,"forcado": boolean,"id": string,"justificativa": string | null,"movido_em": string,"movido_por": string | null,"origem": string,"para_etapa_id": string,"permanencia_horas": number | null,"processo_id": string,"retrocesso": boolean,"tenant_id": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"created_by"?: string | null,"de_etapa_id"?: string | null,"forcado"?: boolean,"id"?: string,"justificativa"?: string | null,"movido_em"?: string,"movido_por"?: string | null,"origem"?: string,"para_etapa_id": string,"permanencia_horas"?: number | null,"processo_id": string,"retrocesso"?: boolean,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "created_at"?: string,"created_by"?: string | null,"de_etapa_id"?: string | null,"forcado"?: boolean,"id"?: string,"justificativa"?: string | null,"movido_em"?: string,"movido_por"?: string | null,"origem"?: string,"para_etapa_id"?: string,"permanencia_horas"?: number | null,"processo_id"?: string,"retrocesso"?: boolean,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "processo_etapa_historico_de_etapa_id_fkey"
      columns: ["de_etapa_id"]
isOneToOne: false
      referencedRelation: "kanban_etapa"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_etapa_historico_para_etapa_id_fkey"
      columns: ["para_etapa_id"]
isOneToOne: false
      referencedRelation: "kanban_etapa"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_etapa_historico_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_etapa_historico_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"processo_importacao": {
                  Row: {
                    "agente_carga_id": string | null,"alertas_abertos": number,"beneficio_fiscal_id": string | null,"bl_principal": string | null,"canal": string | null,"cobertura_cambial": boolean,"codigo": string,"concluido_em": string | null,"consome_radar": boolean,"created_at": string,"created_by": string | null,"custo_previsto_brl": number | null,"custo_realizado_brl": number | null,"data_carga_pronta_prevista": string | null,"data_chegada": string | null,"data_desembaraco": string | null,"data_entrega": string | null,"data_limite_pedido": string | null,"data_necessidade": string | null,"data_pedido": string | null,"data_registro_declaracao": string | null,"despachante_id": string | null,"destino_id": string | null,"dias_atraso_eta": number | null,"dias_pausado": number,"empresa_id": string,"eta": string | null,"eta_original": string | null,"etapa_desde": string,"etapa_id": string,"etd": string | null,"fornecedor_principal_id": string | null,"free_time_fim": string | null,"frete_internacional": number | null,"id": string,"importador_registro_parceiro_id": string | null,"incoterm_id": string,"local_incoterm": string | null,"modal": string,"modalidade": string,"moeda_id": string,"motivo_cancelamento": string | null,"motivo_pausa": string | null,"nivel_risco": number | null,"numero_declaracao": string | null,"observacao_md": string | null,"ordem_na_coluna": number | null,"origem_id": string | null,"pais_origem_id": string,"pausado_em": string | null,"pendencias_abertas": number,"prioridade": string,"processo_origem_id": string | null,"recinto_id": string | null,"referencia_interna": string | null,"regime_tributario_id": string | null,"responsavel_id": string | null,"rfq_id": string | null,"saude": string,"saude_motivos": (string)[],"seguradora_id": string | null,"seguro_internacional": number | null,"simulacao_id": string | null,"status": string,"taxa_cambio_prevista": number | null,"tenant_id": string,"tipo_compra": string,"titulo": string,"trading_contrato_id": string | null,"transportadora_id": string | null,"uf_desembaraco_id": string | null,"uf_destino_id": string | null,"updated_at": string,"updated_by": string | null,"valor_cif_usd": number | null,"valor_mercadoria": number | null
                  }
                  ComputedFields: never
                  Insert: {
                    "agente_carga_id"?: string | null,"alertas_abertos"?: number,"beneficio_fiscal_id"?: string | null,"bl_principal"?: string | null,"canal"?: string | null,"cobertura_cambial"?: boolean,"codigo": string,"concluido_em"?: string | null,"consome_radar"?: boolean,"created_at"?: string,"created_by"?: string | null,"custo_previsto_brl"?: number | null,"custo_realizado_brl"?: number | null,"data_carga_pronta_prevista"?: string | null,"data_chegada"?: string | null,"data_desembaraco"?: string | null,"data_entrega"?: string | null,"data_limite_pedido"?: string | null,"data_necessidade"?: string | null,"data_pedido"?: string | null,"data_registro_declaracao"?: string | null,"despachante_id"?: string | null,"destino_id"?: string | null,"dias_atraso_eta"?: number | null,"dias_pausado"?: number,"empresa_id": string,"eta"?: string | null,"eta_original"?: string | null,"etapa_desde"?: string,"etapa_id": string,"etd"?: string | null,"fornecedor_principal_id"?: string | null,"free_time_fim"?: string | null,"frete_internacional"?: number | null,"id"?: string,"importador_registro_parceiro_id"?: string | null,"incoterm_id": string,"local_incoterm"?: string | null,"modal": string,"modalidade": string,"moeda_id": string,"motivo_cancelamento"?: string | null,"motivo_pausa"?: string | null,"nivel_risco"?: number | null,"numero_declaracao"?: string | null,"observacao_md"?: string | null,"ordem_na_coluna"?: number | null,"origem_id"?: string | null,"pais_origem_id": string,"pausado_em"?: string | null,"pendencias_abertas"?: number,"prioridade"?: string,"processo_origem_id"?: string | null,"recinto_id"?: string | null,"referencia_interna"?: string | null,"regime_tributario_id"?: string | null,"responsavel_id"?: string | null,"rfq_id"?: string | null,"saude"?: string,"saude_motivos"?: (string)[],"seguradora_id"?: string | null,"seguro_internacional"?: number | null,"simulacao_id"?: string | null,"status"?: string,"taxa_cambio_prevista"?: number | null,"tenant_id": string,"tipo_compra"?: string,"titulo": string,"trading_contrato_id"?: string | null,"transportadora_id"?: string | null,"uf_desembaraco_id"?: string | null,"uf_destino_id"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"valor_cif_usd"?: number | null,"valor_mercadoria"?: number | null
                  }
                  Update: {
                    "agente_carga_id"?: string | null,"alertas_abertos"?: number,"beneficio_fiscal_id"?: string | null,"bl_principal"?: string | null,"canal"?: string | null,"cobertura_cambial"?: boolean,"codigo"?: string,"concluido_em"?: string | null,"consome_radar"?: boolean,"created_at"?: string,"created_by"?: string | null,"custo_previsto_brl"?: number | null,"custo_realizado_brl"?: number | null,"data_carga_pronta_prevista"?: string | null,"data_chegada"?: string | null,"data_desembaraco"?: string | null,"data_entrega"?: string | null,"data_limite_pedido"?: string | null,"data_necessidade"?: string | null,"data_pedido"?: string | null,"data_registro_declaracao"?: string | null,"despachante_id"?: string | null,"destino_id"?: string | null,"dias_atraso_eta"?: number | null,"dias_pausado"?: number,"empresa_id"?: string,"eta"?: string | null,"eta_original"?: string | null,"etapa_desde"?: string,"etapa_id"?: string,"etd"?: string | null,"fornecedor_principal_id"?: string | null,"free_time_fim"?: string | null,"frete_internacional"?: number | null,"id"?: string,"importador_registro_parceiro_id"?: string | null,"incoterm_id"?: string,"local_incoterm"?: string | null,"modal"?: string,"modalidade"?: string,"moeda_id"?: string,"motivo_cancelamento"?: string | null,"motivo_pausa"?: string | null,"nivel_risco"?: number | null,"numero_declaracao"?: string | null,"observacao_md"?: string | null,"ordem_na_coluna"?: number | null,"origem_id"?: string | null,"pais_origem_id"?: string,"pausado_em"?: string | null,"pendencias_abertas"?: number,"prioridade"?: string,"processo_origem_id"?: string | null,"recinto_id"?: string | null,"referencia_interna"?: string | null,"regime_tributario_id"?: string | null,"responsavel_id"?: string | null,"rfq_id"?: string | null,"saude"?: string,"saude_motivos"?: (string)[],"seguradora_id"?: string | null,"seguro_internacional"?: number | null,"simulacao_id"?: string | null,"status"?: string,"taxa_cambio_prevista"?: number | null,"tenant_id"?: string,"tipo_compra"?: string,"titulo"?: string,"trading_contrato_id"?: string | null,"transportadora_id"?: string | null,"uf_desembaraco_id"?: string | null,"uf_destino_id"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"valor_cif_usd"?: number | null,"valor_mercadoria"?: number | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_processo_importacao_simulacao_id"
      columns: ["simulacao_id"]
isOneToOne: false
      referencedRelation: "simulacao_custo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_importacao_agente_carga_id_fkey"
      columns: ["agente_carga_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_importacao_beneficio_fiscal_id_fkey"
      columns: ["beneficio_fiscal_id"]
isOneToOne: false
      referencedRelation: "beneficio_fiscal_uf"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_importacao_despachante_id_fkey"
      columns: ["despachante_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_importacao_destino_id_fkey"
      columns: ["destino_id"]
isOneToOne: false
      referencedRelation: "local_logistico"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_importacao_empresa_id_fkey"
      columns: ["empresa_id"]
isOneToOne: false
      referencedRelation: "empresa"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_importacao_etapa_id_fkey"
      columns: ["etapa_id"]
isOneToOne: false
      referencedRelation: "kanban_etapa"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_importacao_fornecedor_principal_id_fkey"
      columns: ["fornecedor_principal_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_importacao_fornecedor_principal_id_fkey"
      columns: ["fornecedor_principal_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "processo_importacao_importador_registro_parceiro_id_fkey"
      columns: ["importador_registro_parceiro_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_importacao_incoterm_id_fkey"
      columns: ["incoterm_id"]
isOneToOne: false
      referencedRelation: "incoterm"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_importacao_moeda_id_fkey"
      columns: ["moeda_id"]
isOneToOne: false
      referencedRelation: "moeda"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_importacao_origem_id_fkey"
      columns: ["origem_id"]
isOneToOne: false
      referencedRelation: "local_logistico"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_importacao_pais_origem_id_fkey"
      columns: ["pais_origem_id"]
isOneToOne: false
      referencedRelation: "pais"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_importacao_processo_origem_id_fkey"
      columns: ["processo_origem_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_importacao_recinto_id_fkey"
      columns: ["recinto_id"]
isOneToOne: false
      referencedRelation: "local_logistico"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_importacao_regime_tributario_id_fkey"
      columns: ["regime_tributario_id"]
isOneToOne: false
      referencedRelation: "regime_tributario"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_importacao_rfq_id_fkey"
      columns: ["rfq_id"]
isOneToOne: false
      referencedRelation: "rfq"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_importacao_seguradora_id_fkey"
      columns: ["seguradora_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_importacao_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_importacao_trading_contrato_id_fkey"
      columns: ["trading_contrato_id"]
isOneToOne: false
      referencedRelation: "trading_contrato"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_importacao_transportadora_id_fkey"
      columns: ["transportadora_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_importacao_uf_desembaraco_id_fkey"
      columns: ["uf_desembaraco_id"]
isOneToOne: false
      referencedRelation: "uf"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_importacao_uf_destino_id_fkey"
      columns: ["uf_destino_id"]
isOneToOne: false
      referencedRelation: "uf"
      referencedColumns: ["id"]
    }
                  ]
                },"processo_item": {
                  Row: {
                    "caixas": number | null,"cbm": number | null,"conteiner_id": string | null,"created_at": string,"created_by": string | null,"custo_unit_liquido_previsto_brl": number | null,"custo_unit_liquido_realizado_brl": number | null,"custo_unit_previsto_brl": number | null,"custo_unit_realizado_brl": number | null,"descricao": string,"descricao_en": string | null,"economia_pct": number | null,"exige_licenca": boolean,"fabricante_fornecedor_id": string | null,"id": string,"ncm_id": string,"ordem": number,"pais_origem_id": string | null,"pedido_item_id": string | null,"peso_bruto_kg": number | null,"peso_liquido_kg": number | null,"preco_nacional_ref_brl": number | null,"preco_unitario": number,"processo_id": string,"produto_id": string | null,"quantidade": number,"quantidade_recebida": number | null,"tem_antidumping": boolean,"tenant_id": string,"unidade_id": string,"updated_at": string,"updated_by": string | null,"valor_total": number | null
                  }
                  ComputedFields: never
                  Insert: {
                    "caixas"?: number | null,"cbm"?: number | null,"conteiner_id"?: string | null,"created_at"?: string,"created_by"?: string | null,"custo_unit_liquido_previsto_brl"?: number | null,"custo_unit_liquido_realizado_brl"?: number | null,"custo_unit_previsto_brl"?: number | null,"custo_unit_realizado_brl"?: number | null,"descricao": string,"descricao_en"?: string | null,"economia_pct"?: number | null,"exige_licenca"?: boolean,"fabricante_fornecedor_id"?: string | null,"id"?: string,"ncm_id": string,"ordem": number,"pais_origem_id"?: string | null,"pedido_item_id"?: string | null,"peso_bruto_kg"?: number | null,"peso_liquido_kg"?: number | null,"preco_nacional_ref_brl"?: number | null,"preco_unitario": number,"processo_id": string,"produto_id"?: string | null,"quantidade": number,"quantidade_recebida"?: number | null,"tem_antidumping"?: boolean,"tenant_id": string,"unidade_id": string,"updated_at"?: string,"updated_by"?: string | null,"valor_total"?: number | null
                  }
                  Update: {
                    "caixas"?: number | null,"cbm"?: number | null,"conteiner_id"?: string | null,"created_at"?: string,"created_by"?: string | null,"custo_unit_liquido_previsto_brl"?: number | null,"custo_unit_liquido_realizado_brl"?: number | null,"custo_unit_previsto_brl"?: number | null,"custo_unit_realizado_brl"?: number | null,"descricao"?: string,"descricao_en"?: string | null,"economia_pct"?: number | null,"exige_licenca"?: boolean,"fabricante_fornecedor_id"?: string | null,"id"?: string,"ncm_id"?: string,"ordem"?: number,"pais_origem_id"?: string | null,"pedido_item_id"?: string | null,"peso_bruto_kg"?: number | null,"peso_liquido_kg"?: number | null,"preco_nacional_ref_brl"?: number | null,"preco_unitario"?: number,"processo_id"?: string,"produto_id"?: string | null,"quantidade"?: number,"quantidade_recebida"?: number | null,"tem_antidumping"?: boolean,"tenant_id"?: string,"unidade_id"?: string,"updated_at"?: string,"updated_by"?: string | null,"valor_total"?: number | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_processo_item_conteiner_id"
      columns: ["conteiner_id"]
isOneToOne: false
      referencedRelation: "conteiner"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_item_fabricante_fornecedor_id_fkey"
      columns: ["fabricante_fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_item_fabricante_fornecedor_id_fkey"
      columns: ["fabricante_fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "processo_item_ncm_id_fkey"
      columns: ["ncm_id"]
isOneToOne: false
      referencedRelation: "ncm"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_item_pais_origem_id_fkey"
      columns: ["pais_origem_id"]
isOneToOne: false
      referencedRelation: "pais"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_item_pedido_item_id_fkey"
      columns: ["pedido_item_id"]
isOneToOne: false
      referencedRelation: "pedido_item"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_item_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_item_produto_id_fkey"
      columns: ["produto_id"]
isOneToOne: false
      referencedRelation: "produto"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_item_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_item_unidade_id_fkey"
      columns: ["unidade_id"]
isOneToOne: false
      referencedRelation: "unidade_medida"
      referencedColumns: ["id"]
    }
                  ]
                },"processo_marco": {
                  Row: {
                    "created_at": string,"created_by": string | null,"id": string,"marco_tipo_id": string,"observacao": string | null,"origem": string,"previsto_atual": string | null,"previsto_original": string | null,"processo_id": string,"realizado_em": string | null,"realizado_rastreio_em": string | null,"tenant_id": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"created_by"?: string | null,"id"?: string,"marco_tipo_id": string,"observacao"?: string | null,"origem"?: string,"previsto_atual"?: string | null,"previsto_original"?: string | null,"processo_id": string,"realizado_em"?: string | null,"realizado_rastreio_em"?: string | null,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "created_at"?: string,"created_by"?: string | null,"id"?: string,"marco_tipo_id"?: string,"observacao"?: string | null,"origem"?: string,"previsto_atual"?: string | null,"previsto_original"?: string | null,"processo_id"?: string,"realizado_em"?: string | null,"realizado_rastreio_em"?: string | null,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "processo_marco_marco_tipo_id_fkey"
      columns: ["marco_tipo_id"]
isOneToOne: false
      referencedRelation: "marco_tipo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_marco_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_marco_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"processo_participante": {
                  Row: {
                    "created_at": string,"created_by": string | null,"fornecedor_contato_id": string | null,"id": string,"papel": string,"parceiro_contato_id": string | null,"processo_id": string,"recebe_alertas": boolean,"tenant_id": string,"tipos_alerta": (string)[],"updated_at": string,"updated_by": string | null,"usuario_id": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"created_by"?: string | null,"fornecedor_contato_id"?: string | null,"id"?: string,"papel": string,"parceiro_contato_id"?: string | null,"processo_id": string,"recebe_alertas"?: boolean,"tenant_id": string,"tipos_alerta"?: (string)[],"updated_at"?: string,"updated_by"?: string | null,"usuario_id"?: string | null
                  }
                  Update: {
                    "created_at"?: string,"created_by"?: string | null,"fornecedor_contato_id"?: string | null,"id"?: string,"papel"?: string,"parceiro_contato_id"?: string | null,"processo_id"?: string,"recebe_alertas"?: boolean,"tenant_id"?: string,"tipos_alerta"?: (string)[],"updated_at"?: string,"updated_by"?: string | null,"usuario_id"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "processo_participante_fornecedor_contato_id_fkey"
      columns: ["fornecedor_contato_id"]
isOneToOne: false
      referencedRelation: "fornecedor_contato"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_participante_parceiro_contato_id_fkey"
      columns: ["parceiro_contato_id"]
isOneToOne: false
      referencedRelation: "parceiro_contato"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_participante_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_participante_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"processo_risco": {
                  Row: {
                    "created_at": string,"created_by": string | null,"id": string,"impacto": number,"mitigacao_md": string | null,"motivo_md": string | null,"ocorrencia_id": string | null,"pontuacao": number | null,"probabilidade": number,"processo_id": string,"responsavel_id": string | null,"revisado_em": string | null,"risco_catalogo_id": string,"status": string,"tenant_id": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"created_by"?: string | null,"id"?: string,"impacto": number,"mitigacao_md"?: string | null,"motivo_md"?: string | null,"ocorrencia_id"?: string | null,"pontuacao"?: never,"probabilidade": number,"processo_id": string,"responsavel_id"?: string | null,"revisado_em"?: string | null,"risco_catalogo_id": string,"status"?: string,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "created_at"?: string,"created_by"?: string | null,"id"?: string,"impacto"?: number,"mitigacao_md"?: string | null,"motivo_md"?: string | null,"ocorrencia_id"?: string | null,"pontuacao"?: never,"probabilidade"?: number,"processo_id"?: string,"responsavel_id"?: string | null,"revisado_em"?: string | null,"risco_catalogo_id"?: string,"status"?: string,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_processo_risco_risco_catalogo_id"
      columns: ["risco_catalogo_id"]
isOneToOne: false
      referencedRelation: "risco_catalogo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_risco_ocorrencia_id_fkey"
      columns: ["ocorrencia_id"]
isOneToOne: false
      referencedRelation: "ocorrencia"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_risco_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "processo_risco_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"producao_acompanhamento": {
                  Row: {
                    "atraso_dias": number | null,"created_at": string,"created_by": string | null,"data_pronta_informada": string | null,"descricao": string | null,"fonte": string | null,"id": string,"informado_em": string,"interacao_id": string | null,"marco": string | null,"pct_concluido": number | null,"pedido_id": string,"processo_id": string | null,"registrado_por": string | null,"tenant_id": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "atraso_dias"?: number | null,"created_at"?: string,"created_by"?: string | null,"data_pronta_informada"?: string | null,"descricao"?: string | null,"fonte"?: string | null,"id"?: string,"informado_em": string,"interacao_id"?: string | null,"marco"?: string | null,"pct_concluido"?: number | null,"pedido_id": string,"processo_id"?: string | null,"registrado_por"?: string | null,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "atraso_dias"?: number | null,"created_at"?: string,"created_by"?: string | null,"data_pronta_informada"?: string | null,"descricao"?: string | null,"fonte"?: string | null,"id"?: string,"informado_em"?: string,"interacao_id"?: string | null,"marco"?: string | null,"pct_concluido"?: number | null,"pedido_id"?: string,"processo_id"?: string | null,"registrado_por"?: string | null,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "producao_acompanhamento_interacao_id_fkey"
      columns: ["interacao_id"]
isOneToOne: false
      referencedRelation: "interacao_fornecedor"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "producao_acompanhamento_interacao_id_fkey"
      columns: ["interacao_id"]
isOneToOne: false
      referencedRelation: "vw_minhas_pendencias"
      referencedColumns: ["interacao_id"]
    },{
      foreignKeyName: "producao_acompanhamento_pedido_id_fkey"
      columns: ["pedido_id"]
isOneToOne: false
      referencedRelation: "pedido_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "producao_acompanhamento_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "producao_acompanhamento_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"produto": {
                  Row: {
                    "altura_cm": number | null,"busca": unknown,"caixa_altura_cm": number | null,"caixa_cbm": number | null,"caixa_comprimento_cm": number | null,"caixa_largura_cm": number | null,"caixa_peso_bruto_kg": number | null,"cancelado_em": string | null,"cancelado_por": string | null,"categoria": string | null,"codigo": string,"comprimento_cm": number | null,"contato_alimento": boolean,"created_at": string,"created_by": string | null,"descricao": string | null,"descricao_tecnica_md": string | null,"especificacoes": NonNullable<Json>,"fornecedor_nacional_id": string | null,"foto_url": string | null,"gifts_produto_id": string | null,"gifts_variante_id": string | null,"id": string,"largura_cm": number | null,"marca_terceiro": boolean,"material": string | null,"motivo_cancelamento": string | null,"ncm_confianca": string | null,"ncm_id": string | null,"nome": string,"nome_en": string | null,"nome_zh": string | null,"observacao": string | null,"peso_unit_g": number | null,"preco_alvo_usd": number | null,"preco_nacional_brl": number | null,"preco_nacional_em": string | null,"sku_promo": string | null,"status": string,"tem_bateria": boolean,"tem_radiofrequencia": boolean,"tenant_id": string,"unidade_id": string | null,"unidades_por_caixa": number | null,"updated_at": string,"updated_by": string | null,"uso_infantil": boolean,"volume_anual_estimado": number | null
                  }
                  ComputedFields: never
                  Insert: {
                    "altura_cm"?: number | null,"busca"?: unknown,"caixa_altura_cm"?: number | null,"caixa_cbm"?: never,"caixa_comprimento_cm"?: number | null,"caixa_largura_cm"?: number | null,"caixa_peso_bruto_kg"?: number | null,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"categoria"?: string | null,"codigo": string,"comprimento_cm"?: number | null,"contato_alimento"?: boolean,"created_at"?: string,"created_by"?: string | null,"descricao"?: string | null,"descricao_tecnica_md"?: string | null,"especificacoes"?: NonNullable<Json>,"fornecedor_nacional_id"?: string | null,"foto_url"?: string | null,"gifts_produto_id"?: string | null,"gifts_variante_id"?: string | null,"id"?: string,"largura_cm"?: number | null,"marca_terceiro"?: boolean,"material"?: string | null,"motivo_cancelamento"?: string | null,"ncm_confianca"?: string | null,"ncm_id"?: string | null,"nome": string,"nome_en"?: string | null,"nome_zh"?: string | null,"observacao"?: string | null,"peso_unit_g"?: number | null,"preco_alvo_usd"?: number | null,"preco_nacional_brl"?: number | null,"preco_nacional_em"?: string | null,"sku_promo"?: string | null,"status"?: string,"tem_bateria"?: boolean,"tem_radiofrequencia"?: boolean,"tenant_id": string,"unidade_id"?: string | null,"unidades_por_caixa"?: number | null,"updated_at"?: string,"updated_by"?: string | null,"uso_infantil"?: boolean,"volume_anual_estimado"?: number | null
                  }
                  Update: {
                    "altura_cm"?: number | null,"busca"?: unknown,"caixa_altura_cm"?: number | null,"caixa_cbm"?: never,"caixa_comprimento_cm"?: number | null,"caixa_largura_cm"?: number | null,"caixa_peso_bruto_kg"?: number | null,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"categoria"?: string | null,"codigo"?: string,"comprimento_cm"?: number | null,"contato_alimento"?: boolean,"created_at"?: string,"created_by"?: string | null,"descricao"?: string | null,"descricao_tecnica_md"?: string | null,"especificacoes"?: NonNullable<Json>,"fornecedor_nacional_id"?: string | null,"foto_url"?: string | null,"gifts_produto_id"?: string | null,"gifts_variante_id"?: string | null,"id"?: string,"largura_cm"?: number | null,"marca_terceiro"?: boolean,"material"?: string | null,"motivo_cancelamento"?: string | null,"ncm_confianca"?: string | null,"ncm_id"?: string | null,"nome"?: string,"nome_en"?: string | null,"nome_zh"?: string | null,"observacao"?: string | null,"peso_unit_g"?: number | null,"preco_alvo_usd"?: number | null,"preco_nacional_brl"?: number | null,"preco_nacional_em"?: string | null,"sku_promo"?: string | null,"status"?: string,"tem_bateria"?: boolean,"tem_radiofrequencia"?: boolean,"tenant_id"?: string,"unidade_id"?: string | null,"unidades_por_caixa"?: number | null,"updated_at"?: string,"updated_by"?: string | null,"uso_infantil"?: boolean,"volume_anual_estimado"?: number | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_produto_fornecedor_nacional_id"
      columns: ["fornecedor_nacional_id"]
isOneToOne: false
      referencedRelation: "importador_nacional"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fk_produto_fornecedor_nacional_id"
      columns: ["fornecedor_nacional_id"]
isOneToOne: false
      referencedRelation: "vw_importador_resumo"
      referencedColumns: ["importador_id"]
    },{
      foreignKeyName: "produto_ncm_id_fkey"
      columns: ["ncm_id"]
isOneToOne: false
      referencedRelation: "ncm"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "produto_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "produto_unidade_id_fkey"
      columns: ["unidade_id"]
isOneToOne: false
      referencedRelation: "unidade_medida"
      referencedColumns: ["id"]
    }
                  ]
                },"produto_catalogo_pu": {
                  Row: {
                    "cancelado_em": string | null,"cancelado_por": string | null,"codigo_fabricante": string | null,"confirmado_em": string | null,"created_at": string,"created_by": string | null,"embalagem": string | null,"fabricante_fornecedor_id": string | null,"id": string,"moeda_id": string,"moq": number | null,"motivo_cancelamento": string | null,"nome_fabricante": string | null,"observacao": string | null,"origem_arquivo": string | null,"pagina_arquivo": number | null,"prazo_dias": number | null,"preco_final_unit": number | null,"preco_total": number | null,"preco_unit": number,"produto_id": string,"situacao": string,"tenant_id": string,"unidade_id": string | null,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "cancelado_em"?: string | null,"cancelado_por"?: string | null,"codigo_fabricante"?: string | null,"confirmado_em"?: string | null,"created_at"?: string,"created_by"?: string | null,"embalagem"?: string | null,"fabricante_fornecedor_id"?: string | null,"id"?: string,"moeda_id": string,"moq"?: number | null,"motivo_cancelamento"?: string | null,"nome_fabricante"?: string | null,"observacao"?: string | null,"origem_arquivo"?: string | null,"pagina_arquivo"?: number | null,"prazo_dias"?: number | null,"preco_final_unit"?: number | null,"preco_total"?: number | null,"preco_unit": number,"produto_id": string,"situacao"?: string,"tenant_id": string,"unidade_id"?: string | null,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "cancelado_em"?: string | null,"cancelado_por"?: string | null,"codigo_fabricante"?: string | null,"confirmado_em"?: string | null,"created_at"?: string,"created_by"?: string | null,"embalagem"?: string | null,"fabricante_fornecedor_id"?: string | null,"id"?: string,"moeda_id"?: string,"moq"?: number | null,"motivo_cancelamento"?: string | null,"nome_fabricante"?: string | null,"observacao"?: string | null,"origem_arquivo"?: string | null,"pagina_arquivo"?: number | null,"prazo_dias"?: number | null,"preco_final_unit"?: number | null,"preco_total"?: number | null,"preco_unit"?: number,"produto_id"?: string,"situacao"?: string,"tenant_id"?: string,"unidade_id"?: string | null,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_produto_catalogo_pu_fabricante"
      columns: ["fabricante_fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fk_produto_catalogo_pu_fabricante"
      columns: ["fabricante_fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "fk_produto_catalogo_pu_fabricante_fornecedor_id"
      columns: ["fabricante_fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fk_produto_catalogo_pu_fabricante_fornecedor_id"
      columns: ["fabricante_fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "produto_catalogo_pu_moeda_id_fkey"
      columns: ["moeda_id"]
isOneToOne: false
      referencedRelation: "moeda"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "produto_catalogo_pu_produto_id_fkey"
      columns: ["produto_id"]
isOneToOne: false
      referencedRelation: "produto"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "produto_catalogo_pu_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "produto_catalogo_pu_unidade_id_fkey"
      columns: ["unidade_id"]
isOneToOne: false
      referencedRelation: "unidade_medida"
      referencedColumns: ["id"]
    }
                  ]
                },"produto_conformidade": {
                  Row: {
                    "cancelado_em": string | null,"cancelado_por": string | null,"comprovante_id": string | null,"comprovante_url": string | null,"created_at": string,"created_by": string | null,"id": string,"motivo_cancelamento": string | null,"ncm_exigencia_id": string | null,"numero_registro": string | null,"obrigatoria": boolean,"observacao": string | null,"orgao_anuente_id": string | null,"produto_id": string,"status": string,"tenant_id": string,"tipo": string,"updated_at": string,"updated_by": string | null,"validade": string | null,"verificada_em": string | null,"verificada_por": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "cancelado_em"?: string | null,"cancelado_por"?: string | null,"comprovante_id"?: string | null,"comprovante_url"?: string | null,"created_at"?: string,"created_by"?: string | null,"id"?: string,"motivo_cancelamento"?: string | null,"ncm_exigencia_id"?: string | null,"numero_registro"?: string | null,"obrigatoria"?: boolean,"observacao"?: string | null,"orgao_anuente_id"?: string | null,"produto_id": string,"status"?: string,"tenant_id": string,"tipo": string,"updated_at"?: string,"updated_by"?: string | null,"validade"?: string | null,"verificada_em"?: string | null,"verificada_por"?: string | null
                  }
                  Update: {
                    "cancelado_em"?: string | null,"cancelado_por"?: string | null,"comprovante_id"?: string | null,"comprovante_url"?: string | null,"created_at"?: string,"created_by"?: string | null,"id"?: string,"motivo_cancelamento"?: string | null,"ncm_exigencia_id"?: string | null,"numero_registro"?: string | null,"obrigatoria"?: boolean,"observacao"?: string | null,"orgao_anuente_id"?: string | null,"produto_id"?: string,"status"?: string,"tenant_id"?: string,"tipo"?: string,"updated_at"?: string,"updated_by"?: string | null,"validade"?: string | null,"verificada_em"?: string | null,"verificada_por"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "produto_conformidade_ncm_exigencia_id_fkey"
      columns: ["ncm_exigencia_id"]
isOneToOne: false
      referencedRelation: "ncm_exigencia"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "produto_conformidade_orgao_anuente_id_fkey"
      columns: ["orgao_anuente_id"]
isOneToOne: false
      referencedRelation: "orgao_anuente"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "produto_conformidade_produto_id_fkey"
      columns: ["produto_id"]
isOneToOne: false
      referencedRelation: "produto"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "produto_conformidade_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"produto_preco_historico": {
                  Row: {
                    "cancelado_em": string | null,"cancelado_por": string | null,"cotacao_id": string | null,"cotacao_usada": number | null,"created_at": string,"created_by": string | null,"fonte": string,"fornecedor_exterior_id": string | null,"id": string,"importador_nacional_id": string | null,"moeda_id": string,"motivo_cancelamento": string | null,"observacao": string | null,"origem_arquivo": string | null,"preco": number,"preco_brl": number | null,"produto_id": string,"quantidade": number | null,"referencia_em": string,"tenant_id": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "cancelado_em"?: string | null,"cancelado_por"?: string | null,"cotacao_id"?: string | null,"cotacao_usada"?: number | null,"created_at"?: string,"created_by"?: string | null,"fonte": string,"fornecedor_exterior_id"?: string | null,"id"?: string,"importador_nacional_id"?: string | null,"moeda_id": string,"motivo_cancelamento"?: string | null,"observacao"?: string | null,"origem_arquivo"?: string | null,"preco": number,"preco_brl"?: number | null,"produto_id": string,"quantidade"?: number | null,"referencia_em": string,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "cancelado_em"?: string | null,"cancelado_por"?: string | null,"cotacao_id"?: string | null,"cotacao_usada"?: number | null,"created_at"?: string,"created_by"?: string | null,"fonte"?: string,"fornecedor_exterior_id"?: string | null,"id"?: string,"importador_nacional_id"?: string | null,"moeda_id"?: string,"motivo_cancelamento"?: string | null,"observacao"?: string | null,"origem_arquivo"?: string | null,"preco"?: number,"preco_brl"?: number | null,"produto_id"?: string,"quantidade"?: number | null,"referencia_em"?: string,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_produto_preco_historico_fornecedor"
      columns: ["fornecedor_exterior_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fk_produto_preco_historico_fornecedor"
      columns: ["fornecedor_exterior_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "fk_produto_preco_historico_fornecedor_exterior_id"
      columns: ["fornecedor_exterior_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fk_produto_preco_historico_fornecedor_exterior_id"
      columns: ["fornecedor_exterior_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "fk_produto_preco_historico_importador_nacional_id"
      columns: ["importador_nacional_id"]
isOneToOne: false
      referencedRelation: "importador_nacional"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fk_produto_preco_historico_importador_nacional_id"
      columns: ["importador_nacional_id"]
isOneToOne: false
      referencedRelation: "vw_importador_resumo"
      referencedColumns: ["importador_id"]
    },{
      foreignKeyName: "produto_preco_historico_cotacao_id_fkey"
      columns: ["cotacao_id"]
isOneToOne: false
      referencedRelation: "cotacao_moeda"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "produto_preco_historico_moeda_id_fkey"
      columns: ["moeda_id"]
isOneToOne: false
      referencedRelation: "moeda"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "produto_preco_historico_produto_id_fkey"
      columns: ["produto_id"]
isOneToOne: false
      referencedRelation: "produto"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "produto_preco_historico_tenant_id_fkey"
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
                },"radar_movimento": {
                  Row: {
                    "created_at": string,"created_by": string | null,"data_referencia": string,"declaracao_id": string | null,"empresa_id": string,"id": string,"observacao": string | null,"previsto": boolean,"processo_id": string | null,"tenant_id": string,"updated_at": string,"updated_by": string | null,"valor_usd": number
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"created_by"?: string | null,"data_referencia": string,"declaracao_id"?: string | null,"empresa_id": string,"id"?: string,"observacao"?: string | null,"previsto"?: boolean,"processo_id"?: string | null,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null,"valor_usd": number
                  }
                  Update: {
                    "created_at"?: string,"created_by"?: string | null,"data_referencia"?: string,"declaracao_id"?: string | null,"empresa_id"?: string,"id"?: string,"observacao"?: string | null,"previsto"?: boolean,"processo_id"?: string | null,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null,"valor_usd"?: number
                  }
                  Relationships: [
                    {
      foreignKeyName: "radar_movimento_declaracao_id_fkey"
      columns: ["declaracao_id"]
isOneToOne: false
      referencedRelation: "declaracao_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "radar_movimento_empresa_id_fkey"
      columns: ["empresa_id"]
isOneToOne: false
      referencedRelation: "empresa"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "radar_movimento_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "radar_movimento_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"rastreio_evento": {
                  Row: {
                    "codigo": string,"conteiner_id": string | null,"created_at": string,"created_by": string | null,"descricao_original": string | null,"digitado_por": string | null,"e_previsao": boolean,"embarque_id": string,"fonte_id": string | null,"hash_evento": string,"id": string,"id_externo": string | null,"item_bruto_id": string | null,"local_bruto": string | null,"local_id": string | null,"navio": string | null,"ocorrido_em": string,"recebido_em": string,"tenant_id": string,"updated_at": string,"updated_by": string | null,"viagem": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "codigo": string,"conteiner_id"?: string | null,"created_at"?: string,"created_by"?: string | null,"descricao_original"?: string | null,"digitado_por"?: string | null,"e_previsao"?: boolean,"embarque_id": string,"fonte_id"?: string | null,"hash_evento": string,"id"?: string,"id_externo"?: string | null,"item_bruto_id"?: string | null,"local_bruto"?: string | null,"local_id"?: string | null,"navio"?: string | null,"ocorrido_em": string,"recebido_em"?: string,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null,"viagem"?: string | null
                  }
                  Update: {
                    "codigo"?: string,"conteiner_id"?: string | null,"created_at"?: string,"created_by"?: string | null,"descricao_original"?: string | null,"digitado_por"?: string | null,"e_previsao"?: boolean,"embarque_id"?: string,"fonte_id"?: string | null,"hash_evento"?: string,"id"?: string,"id_externo"?: string | null,"item_bruto_id"?: string | null,"local_bruto"?: string | null,"local_id"?: string | null,"navio"?: string | null,"ocorrido_em"?: string,"recebido_em"?: string,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null,"viagem"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "rastreio_evento_conteiner_id_fkey"
      columns: ["conteiner_id"]
isOneToOne: false
      referencedRelation: "conteiner"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "rastreio_evento_embarque_id_fkey"
      columns: ["embarque_id"]
isOneToOne: false
      referencedRelation: "embarque"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "rastreio_evento_fonte_id_fkey"
      columns: ["fonte_id"]
isOneToOne: false
      referencedRelation: "fonte_dados"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "rastreio_evento_item_bruto_id_fkey"
      columns: ["item_bruto_id"]
isOneToOne: false
      referencedRelation: "fonte_item_bruto"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "rastreio_evento_local_id_fkey"
      columns: ["local_id"]
isOneToOne: false
      referencedRelation: "local_logistico"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "rastreio_evento_tenant_id_fkey"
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
                },"recebimento": {
                  Row: {
                    "conferente_id": string | null,"created_at": string,"created_by": string | null,"entrada_estoque_em": string | null,"estoki_recebimento_id": string | null,"fotos_anexo_ids": (string)[],"id": string,"lacre_conferido": boolean | null,"lacre_integro": boolean | null,"local": string | null,"observacao_md": string | null,"origem": string,"processo_id": string,"recebido_em": string | null,"status": string,"tenant_id": string,"transporte_id": string | null,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "conferente_id"?: string | null,"created_at"?: string,"created_by"?: string | null,"entrada_estoque_em"?: string | null,"estoki_recebimento_id"?: string | null,"fotos_anexo_ids"?: (string)[],"id"?: string,"lacre_conferido"?: boolean | null,"lacre_integro"?: boolean | null,"local"?: string | null,"observacao_md"?: string | null,"origem"?: string,"processo_id": string,"recebido_em"?: string | null,"status"?: string,"tenant_id": string,"transporte_id"?: string | null,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "conferente_id"?: string | null,"created_at"?: string,"created_by"?: string | null,"entrada_estoque_em"?: string | null,"estoki_recebimento_id"?: string | null,"fotos_anexo_ids"?: (string)[],"id"?: string,"lacre_conferido"?: boolean | null,"lacre_integro"?: boolean | null,"local"?: string | null,"observacao_md"?: string | null,"origem"?: string,"processo_id"?: string,"recebido_em"?: string | null,"status"?: string,"tenant_id"?: string,"transporte_id"?: string | null,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "recebimento_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "recebimento_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "recebimento_transporte_id_fkey"
      columns: ["transporte_id"]
isOneToOne: false
      referencedRelation: "transporte_interno"
      referencedColumns: ["id"]
    }
                  ]
                },"recebimento_item": {
                  Row: {
                    "created_at": string,"created_by": string | null,"divergencia": number | null,"foto_anexo_id": string | null,"id": string,"observacao": string | null,"processo_item_id": string,"quantidade_avariada": number,"quantidade_esperada": number,"quantidade_fora_especificacao": number,"quantidade_recebida": number | null,"recebimento_id": string,"tenant_id": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"created_by"?: string | null,"divergencia"?: never,"foto_anexo_id"?: string | null,"id"?: string,"observacao"?: string | null,"processo_item_id": string,"quantidade_avariada"?: number,"quantidade_esperada": number,"quantidade_fora_especificacao"?: number,"quantidade_recebida"?: number | null,"recebimento_id": string,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "created_at"?: string,"created_by"?: string | null,"divergencia"?: never,"foto_anexo_id"?: string | null,"id"?: string,"observacao"?: string | null,"processo_item_id"?: string,"quantidade_avariada"?: number,"quantidade_esperada"?: number,"quantidade_fora_especificacao"?: number,"quantidade_recebida"?: number | null,"recebimento_id"?: string,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "recebimento_item_foto_anexo_id_fkey"
      columns: ["foto_anexo_id"]
isOneToOne: false
      referencedRelation: "anexo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "recebimento_item_processo_item_id_fkey"
      columns: ["processo_item_id"]
isOneToOne: false
      referencedRelation: "processo_item"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "recebimento_item_recebimento_id_fkey"
      columns: ["recebimento_id"]
isOneToOne: false
      referencedRelation: "recebimento"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "recebimento_item_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"reclamacao_fornecedor": {
                  Row: {
                    "aberta_em": string,"acordo_cumprido": boolean | null,"acordo_tipo": string | null,"codigo": string,"created_at": string,"created_by": string | null,"descricao_md": string,"encerrada_em": string | null,"fornecedor_id": string,"id": string,"moeda_id": string | null,"motivo": string,"ocorrencia_id": string | null,"pedido_id": string | null,"processo_id": string,"quantidade_afetada": number | null,"status": string,"tenant_id": string,"updated_at": string,"updated_by": string | null,"valor_acordado": number | null,"valor_pleiteado": number | null
                  }
                  ComputedFields: never
                  Insert: {
                    "aberta_em": string,"acordo_cumprido"?: boolean | null,"acordo_tipo"?: string | null,"codigo": string,"created_at"?: string,"created_by"?: string | null,"descricao_md": string,"encerrada_em"?: string | null,"fornecedor_id": string,"id"?: string,"moeda_id"?: string | null,"motivo": string,"ocorrencia_id"?: string | null,"pedido_id"?: string | null,"processo_id": string,"quantidade_afetada"?: number | null,"status"?: string,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null,"valor_acordado"?: number | null,"valor_pleiteado"?: number | null
                  }
                  Update: {
                    "aberta_em"?: string,"acordo_cumprido"?: boolean | null,"acordo_tipo"?: string | null,"codigo"?: string,"created_at"?: string,"created_by"?: string | null,"descricao_md"?: string,"encerrada_em"?: string | null,"fornecedor_id"?: string,"id"?: string,"moeda_id"?: string | null,"motivo"?: string,"ocorrencia_id"?: string | null,"pedido_id"?: string | null,"processo_id"?: string,"quantidade_afetada"?: number | null,"status"?: string,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null,"valor_acordado"?: number | null,"valor_pleiteado"?: number | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "reclamacao_fornecedor_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "reclamacao_fornecedor_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "reclamacao_fornecedor_moeda_id_fkey"
      columns: ["moeda_id"]
isOneToOne: false
      referencedRelation: "moeda"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "reclamacao_fornecedor_ocorrencia_id_fkey"
      columns: ["ocorrencia_id"]
isOneToOne: false
      referencedRelation: "ocorrencia"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "reclamacao_fornecedor_pedido_id_fkey"
      columns: ["pedido_id"]
isOneToOne: false
      referencedRelation: "pedido_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "reclamacao_fornecedor_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "reclamacao_fornecedor_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"regime_tributario": {
                  Row: {
                    "base_legal": string | null,"codigo": string,"created_at": string,"created_by": string | null,"descricao_md": string | null,"id": string,"nome": string,"tributos_aplicaveis": (string)[],"updated_at": string,"updated_by": string | null,"versao_formula": string,"vigencia_fim": string | null,"vigencia_inicio": string
                  }
                  ComputedFields: never
                  Insert: {
                    "base_legal"?: string | null,"codigo": string,"created_at"?: string,"created_by"?: string | null,"descricao_md"?: string | null,"id"?: string,"nome": string,"tributos_aplicaveis": (string)[],"updated_at"?: string,"updated_by"?: string | null,"versao_formula": string,"vigencia_fim"?: string | null,"vigencia_inicio": string
                  }
                  Update: {
                    "base_legal"?: string | null,"codigo"?: string,"created_at"?: string,"created_by"?: string | null,"descricao_md"?: string | null,"id"?: string,"nome"?: string,"tributos_aplicaveis"?: (string)[],"updated_at"?: string,"updated_by"?: string | null,"versao_formula"?: string,"vigencia_fim"?: string | null,"vigencia_inicio"?: string
                  }
                  Relationships: [
                    
                  ]
                },"regra_alerta": {
                  Row: {
                    "ativo": boolean,"avisa_externos": boolean,"canais": (string)[],"codigo": string,"created_at": string,"created_by": string | null,"cria_ocorrencia": boolean,"cria_tarefa": boolean,"descricao_md": string,"evento_origem": string | null,"gatilho": string,"id": string,"nome": string,"orientacao_md": string | null,"papeis_destino": (string)[],"parametros": NonNullable<Json>,"severidade": string,"tenant_id": string,"tipo": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "ativo"?: boolean,"avisa_externos"?: boolean,"canais"?: (string)[],"codigo": string,"created_at"?: string,"created_by"?: string | null,"cria_ocorrencia"?: boolean,"cria_tarefa"?: boolean,"descricao_md": string,"evento_origem"?: string | null,"gatilho": string,"id"?: string,"nome": string,"orientacao_md"?: string | null,"papeis_destino"?: (string)[],"parametros"?: NonNullable<Json>,"severidade": string,"tenant_id": string,"tipo": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "ativo"?: boolean,"avisa_externos"?: boolean,"canais"?: (string)[],"codigo"?: string,"created_at"?: string,"created_by"?: string | null,"cria_ocorrencia"?: boolean,"cria_tarefa"?: boolean,"descricao_md"?: string,"evento_origem"?: string | null,"gatilho"?: string,"id"?: string,"nome"?: string,"orientacao_md"?: string | null,"papeis_destino"?: (string)[],"parametros"?: NonNullable<Json>,"severidade"?: string,"tenant_id"?: string,"tipo"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "regra_alerta_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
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
                },"rfq": {
                  Row: {
                    "cancelado_em": string | null,"cancelado_por": string | null,"codigo": string,"condicao_pagamento_desejada": string | null,"cotacao_vencedora_id": string | null,"created_at": string,"created_by": string | null,"decisao_md": string | null,"descricao_md": string | null,"destino_id": string | null,"empresa_id": string | null,"exige_amostra": boolean,"exige_inspecao": boolean,"id": string,"incoterm_id": string | null,"moeda_id": string,"motivo_cancelamento": string | null,"porto_embarque_id": string | null,"prazo_entrega_desejado": string | null,"prazo_resposta": string | null,"processo_id": string | null,"responsavel_id": string | null,"status": string,"tenant_id": string,"titulo": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "cancelado_em"?: string | null,"cancelado_por"?: string | null,"codigo": string,"condicao_pagamento_desejada"?: string | null,"cotacao_vencedora_id"?: string | null,"created_at"?: string,"created_by"?: string | null,"decisao_md"?: string | null,"descricao_md"?: string | null,"destino_id"?: string | null,"empresa_id"?: string | null,"exige_amostra"?: boolean,"exige_inspecao"?: boolean,"id"?: string,"incoterm_id"?: string | null,"moeda_id": string,"motivo_cancelamento"?: string | null,"porto_embarque_id"?: string | null,"prazo_entrega_desejado"?: string | null,"prazo_resposta"?: string | null,"processo_id"?: string | null,"responsavel_id"?: string | null,"status"?: string,"tenant_id": string,"titulo": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "cancelado_em"?: string | null,"cancelado_por"?: string | null,"codigo"?: string,"condicao_pagamento_desejada"?: string | null,"cotacao_vencedora_id"?: string | null,"created_at"?: string,"created_by"?: string | null,"decisao_md"?: string | null,"descricao_md"?: string | null,"destino_id"?: string | null,"empresa_id"?: string | null,"exige_amostra"?: boolean,"exige_inspecao"?: boolean,"id"?: string,"incoterm_id"?: string | null,"moeda_id"?: string,"motivo_cancelamento"?: string | null,"porto_embarque_id"?: string | null,"prazo_entrega_desejado"?: string | null,"prazo_resposta"?: string | null,"processo_id"?: string | null,"responsavel_id"?: string | null,"status"?: string,"tenant_id"?: string,"titulo"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_rfq_cotacao_vencedora"
      columns: ["cotacao_vencedora_id"]
isOneToOne: false
      referencedRelation: "cotacao_fornecedor"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fk_rfq_cotacao_vencedora_id"
      columns: ["cotacao_vencedora_id"]
isOneToOne: false
      referencedRelation: "cotacao_fornecedor"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fk_rfq_processo_id"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "rfq_destino_id_fkey"
      columns: ["destino_id"]
isOneToOne: false
      referencedRelation: "local_logistico"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "rfq_empresa_id_fkey"
      columns: ["empresa_id"]
isOneToOne: false
      referencedRelation: "empresa"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "rfq_incoterm_id_fkey"
      columns: ["incoterm_id"]
isOneToOne: false
      referencedRelation: "incoterm"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "rfq_moeda_id_fkey"
      columns: ["moeda_id"]
isOneToOne: false
      referencedRelation: "moeda"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "rfq_porto_embarque_id_fkey"
      columns: ["porto_embarque_id"]
isOneToOne: false
      referencedRelation: "local_logistico"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "rfq_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"rfq_convite": {
                  Row: {
                    "canal": string,"cancelado_em": string | null,"cancelado_por": string | null,"contato_id": string | null,"created_at": string,"created_by": string | null,"enviado_em": string | null,"fornecedor_id": string,"id": string,"lembretes_enviados": number,"link_publico_id": string | null,"modelo_mensagem_id": string | null,"motivo_cancelamento": string | null,"motivo_recusa": string | null,"rfq_id": string,"status": string,"tenant_id": string,"ultimo_lembrete_em": string | null,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "canal": string,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"contato_id"?: string | null,"created_at"?: string,"created_by"?: string | null,"enviado_em"?: string | null,"fornecedor_id": string,"id"?: string,"lembretes_enviados"?: number,"link_publico_id"?: string | null,"modelo_mensagem_id"?: string | null,"motivo_cancelamento"?: string | null,"motivo_recusa"?: string | null,"rfq_id": string,"status"?: string,"tenant_id": string,"ultimo_lembrete_em"?: string | null,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "canal"?: string,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"contato_id"?: string | null,"created_at"?: string,"created_by"?: string | null,"enviado_em"?: string | null,"fornecedor_id"?: string,"id"?: string,"lembretes_enviados"?: number,"link_publico_id"?: string | null,"modelo_mensagem_id"?: string | null,"motivo_cancelamento"?: string | null,"motivo_recusa"?: string | null,"rfq_id"?: string,"status"?: string,"tenant_id"?: string,"ultimo_lembrete_em"?: string | null,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_rfq_convite_modelo_mensagem_id"
      columns: ["modelo_mensagem_id"]
isOneToOne: false
      referencedRelation: "modelo_mensagem"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "rfq_convite_contato_id_fkey"
      columns: ["contato_id"]
isOneToOne: false
      referencedRelation: "fornecedor_contato"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "rfq_convite_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "rfq_convite_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "rfq_convite_modelo_mensagem_id_fkey"
      columns: ["modelo_mensagem_id"]
isOneToOne: false
      referencedRelation: "modelo_mensagem"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "rfq_convite_rfq_id_fkey"
      columns: ["rfq_id"]
isOneToOne: false
      referencedRelation: "rfq"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "rfq_convite_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"rfq_item": {
                  Row: {
                    "cancelado_em": string | null,"cancelado_por": string | null,"created_at": string,"created_by": string | null,"descricao": string,"embalagem_md": string | null,"especificacao_md": string,"foto_referencia_anexo_id": string | null,"id": string,"motivo_cancelamento": string | null,"norma_exigida": string | null,"ordem": number,"personalizacao_md": string | null,"preco_alvo": number | null,"produto_id": string | null,"quantidades": (number)[],"rfq_id": string,"tenant_id": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "cancelado_em"?: string | null,"cancelado_por"?: string | null,"created_at"?: string,"created_by"?: string | null,"descricao": string,"embalagem_md"?: string | null,"especificacao_md": string,"foto_referencia_anexo_id"?: string | null,"id"?: string,"motivo_cancelamento"?: string | null,"norma_exigida"?: string | null,"ordem": number,"personalizacao_md"?: string | null,"preco_alvo"?: number | null,"produto_id"?: string | null,"quantidades": (number)[],"rfq_id": string,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "cancelado_em"?: string | null,"cancelado_por"?: string | null,"created_at"?: string,"created_by"?: string | null,"descricao"?: string,"embalagem_md"?: string | null,"especificacao_md"?: string,"foto_referencia_anexo_id"?: string | null,"id"?: string,"motivo_cancelamento"?: string | null,"norma_exigida"?: string | null,"ordem"?: number,"personalizacao_md"?: string | null,"preco_alvo"?: number | null,"produto_id"?: string | null,"quantidades"?: (number)[],"rfq_id"?: string,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "rfq_item_produto_id_fkey"
      columns: ["produto_id"]
isOneToOne: false
      referencedRelation: "produto"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "rfq_item_rfq_id_fkey"
      columns: ["rfq_id"]
isOneToOne: false
      referencedRelation: "rfq"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "rfq_item_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"risco_catalogo": {
                  Row: {
                    "aplica_modais": (string)[],"aplica_modalidades": (string)[],"aplica_quando": NonNullable<Json>,"ativo": boolean,"categoria": string,"codigo": string,"como_acontece_md": string,"controle_no_sistema_md": string | null,"created_at": string,"created_by": string | null,"etapa_codigo": string | null,"fonte_url": string | null,"id": string,"impacto_padrao": number,"mitigacao_md": string,"probabilidade_padrao": number,"regra_alerta_id": string | null,"sinal_de_alerta_md": string,"tenant_id": string,"titulo": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "aplica_modais"?: (string)[],"aplica_modalidades"?: (string)[],"aplica_quando"?: NonNullable<Json>,"ativo"?: boolean,"categoria": string,"codigo": string,"como_acontece_md": string,"controle_no_sistema_md"?: string | null,"created_at"?: string,"created_by"?: string | null,"etapa_codigo"?: string | null,"fonte_url"?: string | null,"id"?: string,"impacto_padrao": number,"mitigacao_md": string,"probabilidade_padrao": number,"regra_alerta_id"?: string | null,"sinal_de_alerta_md": string,"tenant_id": string,"titulo": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "aplica_modais"?: (string)[],"aplica_modalidades"?: (string)[],"aplica_quando"?: NonNullable<Json>,"ativo"?: boolean,"categoria"?: string,"codigo"?: string,"como_acontece_md"?: string,"controle_no_sistema_md"?: string | null,"created_at"?: string,"created_by"?: string | null,"etapa_codigo"?: string | null,"fonte_url"?: string | null,"id"?: string,"impacto_padrao"?: number,"mitigacao_md"?: string,"probabilidade_padrao"?: number,"regra_alerta_id"?: string | null,"sinal_de_alerta_md"?: string,"tenant_id"?: string,"titulo"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_risco_catalogo_regra_alerta_id"
      columns: ["regra_alerta_id"]
isOneToOne: false
      referencedRelation: "regra_alerta"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "risco_catalogo_regra_alerta_id_fkey"
      columns: ["regra_alerta_id"]
isOneToOne: false
      referencedRelation: "regra_alerta"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "risco_catalogo_tenant_id_fkey"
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
                },"rota_logistica": {
                  Row: {
                    "armador_parceiro_id": string | null,"com_transbordo": boolean | null,"conferido_em": string | null,"created_at": string,"created_by": string | null,"destino_id": string,"fonte_url": string | null,"frequencia": string | null,"id": string,"modal": string,"origem_id": string,"servico": string | null,"transit_max_dias": number | null,"transit_min_dias": number | null,"transit_tipico_dias": number,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "armador_parceiro_id"?: string | null,"com_transbordo"?: boolean | null,"conferido_em"?: string | null,"created_at"?: string,"created_by"?: string | null,"destino_id": string,"fonte_url"?: string | null,"frequencia"?: string | null,"id"?: string,"modal": string,"origem_id": string,"servico"?: string | null,"transit_max_dias"?: number | null,"transit_min_dias"?: number | null,"transit_tipico_dias": number,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "armador_parceiro_id"?: string | null,"com_transbordo"?: boolean | null,"conferido_em"?: string | null,"created_at"?: string,"created_by"?: string | null,"destino_id"?: string,"fonte_url"?: string | null,"frequencia"?: string | null,"id"?: string,"modal"?: string,"origem_id"?: string,"servico"?: string | null,"transit_max_dias"?: number | null,"transit_min_dias"?: number | null,"transit_tipico_dias"?: number,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_rota_logistica_armador_parceiro_id"
      columns: ["armador_parceiro_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fk_rota_logistica_destino"
      columns: ["destino_id"]
isOneToOne: false
      referencedRelation: "local_logistico"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fk_rota_logistica_origem"
      columns: ["origem_id"]
isOneToOne: false
      referencedRelation: "local_logistico"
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
                },"seguro_carga": {
                  Row: {
                    "anexo_id": string | null,"apolice": string | null,"averbacao": string | null,"cobertura": string | null,"cobre_porta_a_porta": boolean | null,"contratado_por": string,"created_at": string,"created_by": string | null,"franquia_md": string | null,"id": string,"moeda_id": string | null,"premio": number | null,"processo_id": string,"seguradora_id": string | null,"sinistro_aberto": boolean,"tenant_id": string,"updated_at": string,"updated_by": string | null,"valor_segurado": number | null,"vigencia_fim": string | null,"vigencia_inicio": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "anexo_id"?: string | null,"apolice"?: string | null,"averbacao"?: string | null,"cobertura"?: string | null,"cobre_porta_a_porta"?: boolean | null,"contratado_por": string,"created_at"?: string,"created_by"?: string | null,"franquia_md"?: string | null,"id"?: string,"moeda_id"?: string | null,"premio"?: number | null,"processo_id": string,"seguradora_id"?: string | null,"sinistro_aberto"?: boolean,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null,"valor_segurado"?: number | null,"vigencia_fim"?: string | null,"vigencia_inicio"?: string | null
                  }
                  Update: {
                    "anexo_id"?: string | null,"apolice"?: string | null,"averbacao"?: string | null,"cobertura"?: string | null,"cobre_porta_a_porta"?: boolean | null,"contratado_por"?: string,"created_at"?: string,"created_by"?: string | null,"franquia_md"?: string | null,"id"?: string,"moeda_id"?: string | null,"premio"?: number | null,"processo_id"?: string,"seguradora_id"?: string | null,"sinistro_aberto"?: boolean,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null,"valor_segurado"?: number | null,"vigencia_fim"?: string | null,"vigencia_inicio"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "seguro_carga_anexo_id_fkey"
      columns: ["anexo_id"]
isOneToOne: false
      referencedRelation: "anexo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "seguro_carga_moeda_id_fkey"
      columns: ["moeda_id"]
isOneToOne: false
      referencedRelation: "moeda"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "seguro_carga_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "seguro_carga_seguradora_id_fkey"
      columns: ["seguradora_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "seguro_carga_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"simulacao_comparacao": {
                  Row: {
                    "codigo": string,"criterio": string,"decidida_em": string | null,"decidida_por": string | null,"descricao_md": string | null,"id": string,"nome": string,"recomendacao_md": string | null,"riscos_md": string | null,"tenant_id": string,"tipo": string,"vencedora_id": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "codigo": string,"criterio"?: string,"decidida_em"?: string | null,"decidida_por"?: string | null,"descricao_md"?: string | null,"id"?: string,"nome": string,"recomendacao_md"?: string | null,"riscos_md"?: string | null,"tenant_id": string,"tipo": string,"vencedora_id"?: string | null
                  }
                  Update: {
                    "codigo"?: string,"criterio"?: string,"decidida_em"?: string | null,"decidida_por"?: string | null,"descricao_md"?: string | null,"id"?: string,"nome"?: string,"recomendacao_md"?: string | null,"riscos_md"?: string | null,"tenant_id"?: string,"tipo"?: string,"vencedora_id"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_simulacao_comparacao_vencedora_id"
      columns: ["vencedora_id"]
isOneToOne: false
      referencedRelation: "simulacao_custo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "simulacao_comparacao_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"simulacao_custo": {
                  Row: {
                    "avisos": NonNullable<Json>,"beneficio_fiscal_id": string | null,"codigo": string,"comparacao_id": string | null,"cotacao_id": string | null,"custo_total_brl": number | null,"data_referencia": string,"desembolso_caixa": NonNullable<Json>,"despesas": NonNullable<Json>,"destino_id": string | null,"empresa_id": string | null,"entradas": NonNullable<Json>,"fator_nacionalizacao": number | null,"fornecedor_id": string | null,"frete_internacional": number | null,"id": string,"incoterm_id": string,"memoria": NonNullable<Json>,"modal": string,"modalidade": string,"moeda_id": string,"nome": string,"origem_id": string | null,"prazo_total_dias": number | null,"premissas_md": string | null,"processo_id": string | null,"quantidade_conteineres": number | null,"regime_tributario_id": string,"seguro_internacional": number | null,"status": string,"taxa_cambio": number,"tenant_id": string,"tipo_conteiner_id": string | null,"totais": NonNullable<Json>,"trading_contrato_id": string | null,"uf_desembaraco_id": string,"uf_destino_id": string,"versao_motor": string
                  }
                  ComputedFields: never
                  Insert: {
                    "avisos"?: NonNullable<Json>,"beneficio_fiscal_id"?: string | null,"codigo": string,"comparacao_id"?: string | null,"cotacao_id"?: string | null,"custo_total_brl"?: number | null,"data_referencia": string,"desembolso_caixa"?: NonNullable<Json>,"despesas"?: NonNullable<Json>,"destino_id"?: string | null,"empresa_id"?: string | null,"entradas"?: NonNullable<Json>,"fator_nacionalizacao"?: number | null,"fornecedor_id"?: string | null,"frete_internacional"?: number | null,"id"?: string,"incoterm_id": string,"memoria"?: NonNullable<Json>,"modal": string,"modalidade": string,"moeda_id": string,"nome": string,"origem_id"?: string | null,"prazo_total_dias"?: number | null,"premissas_md"?: string | null,"processo_id"?: string | null,"quantidade_conteineres"?: number | null,"regime_tributario_id": string,"seguro_internacional"?: number | null,"status"?: string,"taxa_cambio": number,"tenant_id": string,"tipo_conteiner_id"?: string | null,"totais"?: NonNullable<Json>,"trading_contrato_id"?: string | null,"uf_desembaraco_id": string,"uf_destino_id": string,"versao_motor": string
                  }
                  Update: {
                    "avisos"?: NonNullable<Json>,"beneficio_fiscal_id"?: string | null,"codigo"?: string,"comparacao_id"?: string | null,"cotacao_id"?: string | null,"custo_total_brl"?: number | null,"data_referencia"?: string,"desembolso_caixa"?: NonNullable<Json>,"despesas"?: NonNullable<Json>,"destino_id"?: string | null,"empresa_id"?: string | null,"entradas"?: NonNullable<Json>,"fator_nacionalizacao"?: number | null,"fornecedor_id"?: string | null,"frete_internacional"?: number | null,"id"?: string,"incoterm_id"?: string,"memoria"?: NonNullable<Json>,"modal"?: string,"modalidade"?: string,"moeda_id"?: string,"nome"?: string,"origem_id"?: string | null,"prazo_total_dias"?: number | null,"premissas_md"?: string | null,"processo_id"?: string | null,"quantidade_conteineres"?: number | null,"regime_tributario_id"?: string,"seguro_internacional"?: number | null,"status"?: string,"taxa_cambio"?: number,"tenant_id"?: string,"tipo_conteiner_id"?: string | null,"totais"?: NonNullable<Json>,"trading_contrato_id"?: string | null,"uf_desembaraco_id"?: string,"uf_destino_id"?: string,"versao_motor"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "simulacao_custo_beneficio_fiscal_id_fkey"
      columns: ["beneficio_fiscal_id"]
isOneToOne: false
      referencedRelation: "beneficio_fiscal_uf"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "simulacao_custo_comparacao_id_fkey"
      columns: ["comparacao_id"]
isOneToOne: false
      referencedRelation: "simulacao_comparacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "simulacao_custo_cotacao_id_fkey"
      columns: ["cotacao_id"]
isOneToOne: false
      referencedRelation: "cotacao_fornecedor"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "simulacao_custo_destino_id_fkey"
      columns: ["destino_id"]
isOneToOne: false
      referencedRelation: "local_logistico"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "simulacao_custo_empresa_id_fkey"
      columns: ["empresa_id"]
isOneToOne: false
      referencedRelation: "empresa"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "simulacao_custo_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "simulacao_custo_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "simulacao_custo_incoterm_id_fkey"
      columns: ["incoterm_id"]
isOneToOne: false
      referencedRelation: "incoterm"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "simulacao_custo_moeda_id_fkey"
      columns: ["moeda_id"]
isOneToOne: false
      referencedRelation: "moeda"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "simulacao_custo_origem_id_fkey"
      columns: ["origem_id"]
isOneToOne: false
      referencedRelation: "local_logistico"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "simulacao_custo_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "simulacao_custo_regime_tributario_id_fkey"
      columns: ["regime_tributario_id"]
isOneToOne: false
      referencedRelation: "regime_tributario"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "simulacao_custo_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "simulacao_custo_tipo_conteiner_id_fkey"
      columns: ["tipo_conteiner_id"]
isOneToOne: false
      referencedRelation: "tipo_conteiner"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "simulacao_custo_trading_contrato_id_fkey"
      columns: ["trading_contrato_id"]
isOneToOne: false
      referencedRelation: "trading_contrato"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "simulacao_custo_uf_desembaraco_id_fkey"
      columns: ["uf_desembaraco_id"]
isOneToOne: false
      referencedRelation: "uf"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "simulacao_custo_uf_destino_id_fkey"
      columns: ["uf_destino_id"]
isOneToOne: false
      referencedRelation: "uf"
      referencedColumns: ["id"]
    }
                  ]
                },"simulacao_item": {
                  Row: {
                    "cbm": number | null,"custo_total_brl": number | null,"custo_unitario_brl": number | null,"custo_unitario_liquido_brl": number | null,"descricao": string,"despesas_rateadas_brl": number | null,"economia_pct": number | null,"id": string,"margem_pct": number | null,"ncm_id": string,"ordem": number,"peso_bruto_kg": number | null,"peso_liquido_kg": number | null,"preco_nacional_ref_brl": number | null,"preco_unitario": number,"preco_venda_sugerido_brl": number | null,"produto_id": string | null,"quantidade": number,"simulacao_id": string,"tenant_id": string,"valor_aduaneiro_brl": number | null,"valor_antidumping": number | null,"valor_cbs": number | null,"valor_cofins": number | null,"valor_ibs": number | null,"valor_icms": number | null,"valor_ii": number | null,"valor_ipi": number | null,"valor_pis": number | null
                  }
                  ComputedFields: never
                  Insert: {
                    "cbm"?: number | null,"custo_total_brl"?: number | null,"custo_unitario_brl"?: number | null,"custo_unitario_liquido_brl"?: number | null,"descricao": string,"despesas_rateadas_brl"?: number | null,"economia_pct"?: number | null,"id"?: string,"margem_pct"?: number | null,"ncm_id": string,"ordem": number,"peso_bruto_kg"?: number | null,"peso_liquido_kg"?: number | null,"preco_nacional_ref_brl"?: number | null,"preco_unitario": number,"preco_venda_sugerido_brl"?: number | null,"produto_id"?: string | null,"quantidade": number,"simulacao_id": string,"tenant_id": string,"valor_aduaneiro_brl"?: number | null,"valor_antidumping"?: number | null,"valor_cbs"?: number | null,"valor_cofins"?: number | null,"valor_ibs"?: number | null,"valor_icms"?: number | null,"valor_ii"?: number | null,"valor_ipi"?: number | null,"valor_pis"?: number | null
                  }
                  Update: {
                    "cbm"?: number | null,"custo_total_brl"?: number | null,"custo_unitario_brl"?: number | null,"custo_unitario_liquido_brl"?: number | null,"descricao"?: string,"despesas_rateadas_brl"?: number | null,"economia_pct"?: number | null,"id"?: string,"margem_pct"?: number | null,"ncm_id"?: string,"ordem"?: number,"peso_bruto_kg"?: number | null,"peso_liquido_kg"?: number | null,"preco_nacional_ref_brl"?: number | null,"preco_unitario"?: number,"preco_venda_sugerido_brl"?: number | null,"produto_id"?: string | null,"quantidade"?: number,"simulacao_id"?: string,"tenant_id"?: string,"valor_aduaneiro_brl"?: number | null,"valor_antidumping"?: number | null,"valor_cbs"?: number | null,"valor_cofins"?: number | null,"valor_ibs"?: number | null,"valor_icms"?: number | null,"valor_ii"?: number | null,"valor_ipi"?: number | null,"valor_pis"?: number | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "simulacao_item_ncm_id_fkey"
      columns: ["ncm_id"]
isOneToOne: false
      referencedRelation: "ncm"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "simulacao_item_produto_id_fkey"
      columns: ["produto_id"]
isOneToOne: false
      referencedRelation: "produto"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "simulacao_item_simulacao_id_fkey"
      columns: ["simulacao_id"]
isOneToOne: false
      referencedRelation: "simulacao_custo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "simulacao_item_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"sobreestadia": {
                  Row: {
                    "conteiner_id": string | null,"contestada": boolean,"created_at": string,"created_by": string | null,"custo_lancamento_id": string | null,"dias": number | null,"embarque_id": string | null,"fim": string | null,"id": string,"inicio": string,"moeda_id": string | null,"motivo_md": string | null,"processo_id": string,"tarifa_dia": number | null,"tenant_id": string,"tipo": string,"updated_at": string,"updated_by": string | null,"valor_cobrado": number | null,"valor_previsto": number | null
                  }
                  ComputedFields: never
                  Insert: {
                    "conteiner_id"?: string | null,"contestada"?: boolean,"created_at"?: string,"created_by"?: string | null,"custo_lancamento_id"?: string | null,"dias"?: number | null,"embarque_id"?: string | null,"fim"?: string | null,"id"?: string,"inicio": string,"moeda_id"?: string | null,"motivo_md"?: string | null,"processo_id": string,"tarifa_dia"?: number | null,"tenant_id": string,"tipo": string,"updated_at"?: string,"updated_by"?: string | null,"valor_cobrado"?: number | null,"valor_previsto"?: number | null
                  }
                  Update: {
                    "conteiner_id"?: string | null,"contestada"?: boolean,"created_at"?: string,"created_by"?: string | null,"custo_lancamento_id"?: string | null,"dias"?: number | null,"embarque_id"?: string | null,"fim"?: string | null,"id"?: string,"inicio"?: string,"moeda_id"?: string | null,"motivo_md"?: string | null,"processo_id"?: string,"tarifa_dia"?: number | null,"tenant_id"?: string,"tipo"?: string,"updated_at"?: string,"updated_by"?: string | null,"valor_cobrado"?: number | null,"valor_previsto"?: number | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_sobreestadia_custo_lancamento_id"
      columns: ["custo_lancamento_id"]
isOneToOne: false
      referencedRelation: "custo_lancamento"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "sobreestadia_conteiner_id_fkey"
      columns: ["conteiner_id"]
isOneToOne: false
      referencedRelation: "conteiner"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "sobreestadia_embarque_id_fkey"
      columns: ["embarque_id"]
isOneToOne: false
      referencedRelation: "embarque"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "sobreestadia_moeda_id_fkey"
      columns: ["moeda_id"]
isOneToOne: false
      referencedRelation: "moeda"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "sobreestadia_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "sobreestadia_tenant_id_fkey"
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
                },"tarifa_local": {
                  Row: {
                    "base": string,"conferido_em": string | null,"created_at": string,"created_by": string | null,"fonte_url": string | null,"id": string,"local_id": string,"minimo": number | null,"moeda_id": string,"ordem_periodo": number | null,"periodo_dias": number | null,"servico": string,"tipo_conteiner_id": string | null,"updated_at": string,"updated_by": string | null,"valor": number,"vigencia_fim": string | null,"vigencia_inicio": string
                  }
                  ComputedFields: never
                  Insert: {
                    "base": string,"conferido_em"?: string | null,"created_at"?: string,"created_by"?: string | null,"fonte_url"?: string | null,"id"?: string,"local_id": string,"minimo"?: number | null,"moeda_id": string,"ordem_periodo"?: number | null,"periodo_dias"?: number | null,"servico": string,"tipo_conteiner_id"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"valor": number,"vigencia_fim"?: string | null,"vigencia_inicio": string
                  }
                  Update: {
                    "base"?: string,"conferido_em"?: string | null,"created_at"?: string,"created_by"?: string | null,"fonte_url"?: string | null,"id"?: string,"local_id"?: string,"minimo"?: number | null,"moeda_id"?: string,"ordem_periodo"?: number | null,"periodo_dias"?: number | null,"servico"?: string,"tipo_conteiner_id"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"valor"?: number,"vigencia_fim"?: string | null,"vigencia_inicio"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_tarifa_local_local"
      columns: ["local_id"]
isOneToOne: false
      referencedRelation: "local_logistico"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fk_tarifa_local_moeda"
      columns: ["moeda_id"]
isOneToOne: false
      referencedRelation: "moeda"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "fk_tarifa_local_tipo_conteiner"
      columns: ["tipo_conteiner_id"]
isOneToOne: false
      referencedRelation: "tipo_conteiner"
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
                },"tipo_conteiner": {
                  Row: {
                    "altura_int_m": number | null,"ativo": boolean,"carga_max_kg": number | null,"codigo": string,"comprimento_int_m": number | null,"created_at": string,"created_by": string | null,"descricao": string,"id": string,"largura_int_m": number | null,"tara_kg": number | null,"teu": number | null,"updated_at": string,"updated_by": string | null,"volume_util_m3": number | null
                  }
                  ComputedFields: never
                  Insert: {
                    "altura_int_m"?: number | null,"ativo"?: boolean,"carga_max_kg"?: number | null,"codigo": string,"comprimento_int_m"?: number | null,"created_at"?: string,"created_by"?: string | null,"descricao": string,"id"?: string,"largura_int_m"?: number | null,"tara_kg"?: number | null,"teu"?: number | null,"updated_at"?: string,"updated_by"?: string | null,"volume_util_m3"?: number | null
                  }
                  Update: {
                    "altura_int_m"?: number | null,"ativo"?: boolean,"carga_max_kg"?: number | null,"codigo"?: string,"comprimento_int_m"?: number | null,"created_at"?: string,"created_by"?: string | null,"descricao"?: string,"id"?: string,"largura_int_m"?: number | null,"tara_kg"?: number | null,"teu"?: number | null,"updated_at"?: string,"updated_by"?: string | null,"volume_util_m3"?: number | null
                  }
                  Relationships: [
                    
                  ]
                },"trading_contrato": {
                  Row: {
                    "anexo_id": string | null,"ativo": boolean,"base_taxa": string | null,"beneficio_fiscal_id": string | null,"cancelado_em": string | null,"cancelado_por": string | null,"created_at": string,"created_by": string | null,"custos_inclusos_md": string | null,"empresa_id": string,"id": string,"modalidade": string,"motivo_cancelamento": string | null,"parceiro_id": string,"pct_sinal_encomenda": number | null,"prazo_pagamento_md": string | null,"repasse_beneficio_pct": number | null,"taxa_administracao_pct": number | null,"taxa_minima_brl": number | null,"tenant_id": string,"uf_desembaraco_id": string,"updated_at": string,"updated_by": string | null,"vigencia_fim": string | null,"vigencia_inicio": string,"vinculo_portal_unico_em": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "anexo_id"?: string | null,"ativo"?: boolean,"base_taxa"?: string | null,"beneficio_fiscal_id"?: string | null,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"created_at"?: string,"created_by"?: string | null,"custos_inclusos_md"?: string | null,"empresa_id": string,"id"?: string,"modalidade": string,"motivo_cancelamento"?: string | null,"parceiro_id": string,"pct_sinal_encomenda"?: number | null,"prazo_pagamento_md"?: string | null,"repasse_beneficio_pct"?: number | null,"taxa_administracao_pct"?: number | null,"taxa_minima_brl"?: number | null,"tenant_id": string,"uf_desembaraco_id": string,"updated_at"?: string,"updated_by"?: string | null,"vigencia_fim"?: string | null,"vigencia_inicio": string,"vinculo_portal_unico_em"?: string | null
                  }
                  Update: {
                    "anexo_id"?: string | null,"ativo"?: boolean,"base_taxa"?: string | null,"beneficio_fiscal_id"?: string | null,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"created_at"?: string,"created_by"?: string | null,"custos_inclusos_md"?: string | null,"empresa_id"?: string,"id"?: string,"modalidade"?: string,"motivo_cancelamento"?: string | null,"parceiro_id"?: string,"pct_sinal_encomenda"?: number | null,"prazo_pagamento_md"?: string | null,"repasse_beneficio_pct"?: number | null,"taxa_administracao_pct"?: number | null,"taxa_minima_brl"?: number | null,"tenant_id"?: string,"uf_desembaraco_id"?: string,"updated_at"?: string,"updated_by"?: string | null,"vigencia_fim"?: string | null,"vigencia_inicio"?: string,"vinculo_portal_unico_em"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "trading_contrato_beneficio_fiscal_id_fkey"
      columns: ["beneficio_fiscal_id"]
isOneToOne: false
      referencedRelation: "beneficio_fiscal_uf"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "trading_contrato_empresa_id_fkey"
      columns: ["empresa_id"]
isOneToOne: false
      referencedRelation: "empresa"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "trading_contrato_parceiro_id_fkey"
      columns: ["parceiro_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "trading_contrato_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "trading_contrato_uf_desembaraco_id_fkey"
      columns: ["uf_desembaraco_id"]
isOneToOne: false
      referencedRelation: "uf"
      referencedColumns: ["id"]
    }
                  ]
                },"transporte_interno": {
                  Row: {
                    "coleta_agendada": string | null,"coleta_realizada": string | null,"comprovante_anexo_id": string | null,"created_at": string,"created_by": string | null,"cte_chave": string | null,"cte_numero": string | null,"destino_endereco": string,"destino_uf_id": string | null,"entrega_prevista": string | null,"entrega_realizada": string | null,"id": string,"motorista": string | null,"observacao": string | null,"origem_id": string | null,"placa": string | null,"processo_id": string,"seguro_transporte": boolean | null,"status": string,"tenant_id": string,"tipo": string,"transportadora_id": string | null,"updated_at": string,"updated_by": string | null,"valor": number | null
                  }
                  ComputedFields: never
                  Insert: {
                    "coleta_agendada"?: string | null,"coleta_realizada"?: string | null,"comprovante_anexo_id"?: string | null,"created_at"?: string,"created_by"?: string | null,"cte_chave"?: string | null,"cte_numero"?: string | null,"destino_endereco": string,"destino_uf_id"?: string | null,"entrega_prevista"?: string | null,"entrega_realizada"?: string | null,"id"?: string,"motorista"?: string | null,"observacao"?: string | null,"origem_id"?: string | null,"placa"?: string | null,"processo_id": string,"seguro_transporte"?: boolean | null,"status"?: string,"tenant_id": string,"tipo"?: string,"transportadora_id"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"valor"?: number | null
                  }
                  Update: {
                    "coleta_agendada"?: string | null,"coleta_realizada"?: string | null,"comprovante_anexo_id"?: string | null,"created_at"?: string,"created_by"?: string | null,"cte_chave"?: string | null,"cte_numero"?: string | null,"destino_endereco"?: string,"destino_uf_id"?: string | null,"entrega_prevista"?: string | null,"entrega_realizada"?: string | null,"id"?: string,"motorista"?: string | null,"observacao"?: string | null,"origem_id"?: string | null,"placa"?: string | null,"processo_id"?: string,"seguro_transporte"?: boolean | null,"status"?: string,"tenant_id"?: string,"tipo"?: string,"transportadora_id"?: string | null,"updated_at"?: string,"updated_by"?: string | null,"valor"?: number | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "transporte_interno_comprovante_anexo_id_fkey"
      columns: ["comprovante_anexo_id"]
isOneToOne: false
      referencedRelation: "anexo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "transporte_interno_destino_uf_id_fkey"
      columns: ["destino_uf_id"]
isOneToOne: false
      referencedRelation: "uf"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "transporte_interno_origem_id_fkey"
      columns: ["origem_id"]
isOneToOne: false
      referencedRelation: "local_logistico"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "transporte_interno_processo_id_fkey"
      columns: ["processo_id"]
isOneToOne: false
      referencedRelation: "processo_importacao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "transporte_interno_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "transporte_interno_transportadora_id_fkey"
      columns: ["transportadora_id"]
isOneToOne: false
      referencedRelation: "parceiro"
      referencedColumns: ["id"]
    }
                  ]
                },"tributo": {
                  Row: {
                    "ativo": boolean,"base_legal": string | null,"codigo": string,"created_at": string,"created_by": string | null,"esfera": string,"id": string,"nome": string,"ordem_calculo": number,"recuperavel_lucro_real": boolean,"recuperavel_presumido": boolean,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "ativo"?: boolean,"base_legal"?: string | null,"codigo": string,"created_at"?: string,"created_by"?: string | null,"esfera": string,"id"?: string,"nome": string,"ordem_calculo": number,"recuperavel_lucro_real"?: boolean,"recuperavel_presumido"?: boolean,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "ativo"?: boolean,"base_legal"?: string | null,"codigo"?: string,"created_at"?: string,"created_by"?: string | null,"esfera"?: string,"id"?: string,"nome"?: string,"ordem_calculo"?: number,"recuperavel_lucro_real"?: boolean,"recuperavel_presumido"?: boolean,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    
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
                },"unidade_medida": {
                  Row: {
                    "ativo": boolean,"codigo": string,"codigo_siscomex": string | null,"created_at": string,"created_by": string | null,"fator_para_base": number | null,"id": string,"nome": string,"tipo": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "ativo"?: boolean,"codigo": string,"codigo_siscomex"?: string | null,"created_at"?: string,"created_by"?: string | null,"fator_para_base"?: number | null,"id"?: string,"nome": string,"tipo": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "ativo"?: boolean,"codigo"?: string,"codigo_siscomex"?: string | null,"created_at"?: string,"created_by"?: string | null,"fator_para_base"?: number | null,"id"?: string,"nome"?: string,"tipo"?: string,"updated_at"?: string,"updated_by"?: string | null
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
                },"verificacao_execucao": {
                  Row: {
                    "cancelado_em": string | null,"cancelado_por": string | null,"concluida_em": string | null,"created_at": string,"created_by": string | null,"entidade_id": string,"entidade_tipo": string,"id": string,"modelo_id": string,"modelo_versao": number,"motivo_cancelamento": string | null,"parecer_md": string | null,"pontuacao": number | null,"pontuacao_maxima": number | null,"responsavel_id": string | null,"status": string,"tenant_id": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "cancelado_em"?: string | null,"cancelado_por"?: string | null,"concluida_em"?: string | null,"created_at"?: string,"created_by"?: string | null,"entidade_id": string,"entidade_tipo": string,"id"?: string,"modelo_id": string,"modelo_versao": number,"motivo_cancelamento"?: string | null,"parecer_md"?: string | null,"pontuacao"?: number | null,"pontuacao_maxima"?: number | null,"responsavel_id"?: string | null,"status"?: string,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "cancelado_em"?: string | null,"cancelado_por"?: string | null,"concluida_em"?: string | null,"created_at"?: string,"created_by"?: string | null,"entidade_id"?: string,"entidade_tipo"?: string,"id"?: string,"modelo_id"?: string,"modelo_versao"?: number,"motivo_cancelamento"?: string | null,"parecer_md"?: string | null,"pontuacao"?: number | null,"pontuacao_maxima"?: number | null,"responsavel_id"?: string | null,"status"?: string,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "verificacao_execucao_modelo_id_fkey"
      columns: ["modelo_id"]
isOneToOne: false
      referencedRelation: "verificacao_modelo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "verificacao_execucao_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"verificacao_execucao_item": {
                  Row: {
                    "anexo_id": string | null,"cancelado_em": string | null,"cancelado_por": string | null,"created_at": string,"created_by": string | null,"execucao_id": string,"id": string,"modelo_item_id": string,"motivo_cancelamento": string | null,"observacao": string | null,"respondido_em": string | null,"respondido_por": string | null,"resposta": string,"tenant_id": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "anexo_id"?: string | null,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"created_at"?: string,"created_by"?: string | null,"execucao_id": string,"id"?: string,"modelo_item_id": string,"motivo_cancelamento"?: string | null,"observacao"?: string | null,"respondido_em"?: string | null,"respondido_por"?: string | null,"resposta"?: string,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "anexo_id"?: string | null,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"created_at"?: string,"created_by"?: string | null,"execucao_id"?: string,"id"?: string,"modelo_item_id"?: string,"motivo_cancelamento"?: string | null,"observacao"?: string | null,"respondido_em"?: string | null,"respondido_por"?: string | null,"resposta"?: string,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "verificacao_execucao_item_execucao_id_fkey"
      columns: ["execucao_id"]
isOneToOne: false
      referencedRelation: "verificacao_execucao"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "verificacao_execucao_item_modelo_item_id_fkey"
      columns: ["modelo_item_id"]
isOneToOne: false
      referencedRelation: "verificacao_modelo_item"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "verificacao_execucao_item_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"verificacao_modelo": {
                  Row: {
                    "ativo": boolean,"cancelado_em": string | null,"cancelado_por": string | null,"codigo": string,"created_at": string,"created_by": string | null,"descricao_md": string | null,"finalidade": string,"id": string,"motivo_cancelamento": string | null,"nome": string,"pontuacao_minima": number | null,"tenant_id": string,"updated_at": string,"updated_by": string | null,"versao": number
                  }
                  ComputedFields: never
                  Insert: {
                    "ativo"?: boolean,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"codigo": string,"created_at"?: string,"created_by"?: string | null,"descricao_md"?: string | null,"finalidade": string,"id"?: string,"motivo_cancelamento"?: string | null,"nome": string,"pontuacao_minima"?: number | null,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null,"versao"?: number
                  }
                  Update: {
                    "ativo"?: boolean,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"codigo"?: string,"created_at"?: string,"created_by"?: string | null,"descricao_md"?: string | null,"finalidade"?: string,"id"?: string,"motivo_cancelamento"?: string | null,"nome"?: string,"pontuacao_minima"?: number | null,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null,"versao"?: number
                  }
                  Relationships: [
                    {
      foreignKeyName: "verificacao_modelo_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
    }
                  ]
                },"verificacao_modelo_item": {
                  Row: {
                    "ajuda_md": string | null,"cancelado_em": string | null,"cancelado_por": string | null,"created_at": string,"created_by": string | null,"critico": boolean,"exige_evidencia": boolean,"grupo": string | null,"id": string,"modelo_id": string,"motivo_cancelamento": string | null,"ordem": number,"pergunta": string,"peso": number,"risco_catalogo_id": string | null,"tenant_id": string,"updated_at": string,"updated_by": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "ajuda_md"?: string | null,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"created_at"?: string,"created_by"?: string | null,"critico"?: boolean,"exige_evidencia"?: boolean,"grupo"?: string | null,"id"?: string,"modelo_id": string,"motivo_cancelamento"?: string | null,"ordem": number,"pergunta": string,"peso"?: number,"risco_catalogo_id"?: string | null,"tenant_id": string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Update: {
                    "ajuda_md"?: string | null,"cancelado_em"?: string | null,"cancelado_por"?: string | null,"created_at"?: string,"created_by"?: string | null,"critico"?: boolean,"exige_evidencia"?: boolean,"grupo"?: string | null,"id"?: string,"modelo_id"?: string,"motivo_cancelamento"?: string | null,"ordem"?: number,"pergunta"?: string,"peso"?: number,"risco_catalogo_id"?: string | null,"tenant_id"?: string,"updated_at"?: string,"updated_by"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "fk_verificacao_modelo_item_risco_catalogo_id"
      columns: ["risco_catalogo_id"]
isOneToOne: false
      referencedRelation: "risco_catalogo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "verificacao_modelo_item_modelo_id_fkey"
      columns: ["modelo_id"]
isOneToOne: false
      referencedRelation: "verificacao_modelo"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "verificacao_modelo_item_tenant_id_fkey"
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
                    "ativo": boolean,"com_erro": number | null,"destino": string,"idade_minutos": number | null,"mortos": number | null,"pendentes": number | null,"sem_destino": number | null
                  }
                  ComputedFields: never
                  Relationships: [
                    
                  ]
                },"evento_inbox_sem_tratador": {
                  Row: {
                    "mais_antigo": string | null,"mais_recente": string | null,"origem": string | null,"quantidade": number | null,"tipo": string
                  }
                  ComputedFields: never
                  Relationships: [
                    
                  ]
                },"evento_rota_entrada": {
                  Row: {
                    "origem": string | null,"testes_recebidos": number | null,"ultimo_teste_recebido_em": string | null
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
                    "mais_antigo": string | null,"mais_recente": string | null,"origem": string | null,"quantidade": number | null,"tipo": string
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
                    "aceita_inspecao_terceiro": boolean | null,"aceita_trade_assurance": boolean | null,"cidade": string | null,"classe": string,"classe_pontuacao": number,"classe_revisada_em": string | null,"codigo": string,"email_geral": string | null,"embarques_registrados": number | null,"evidencias": number | null,"exporta_direto": boolean | null,"fornecedor_id": string,"importadores_atendidos": number | null,"ja_e_nosso_fornecedor": boolean | null,"nome": string | null,"nome_curto": string | null,"nome_local": string | null,"nota_geral": number | null,"origem": string,"pais": string | null,"provincia": string | null,"sancao_resultado": string,"sancao_triado_em": string | null,"singu_fornecedor_id": string | null,"site": string | null,"status": string,"telefone": string | null,"tem_conta_verificada": boolean,"tipo_declarado": string,"ultimo_dado": string | null,"valor_12m_usd": number | null
                  }
                  ComputedFields: never
                  Relationships: [
                    
                  ]
                },"vw_importador_fornecedores": {
                  Row: {
                    "ativa_ultimos_12m": boolean,"cidade": string | null,"classe": string,"classe_pontuacao": number,"fornecedor_id": string,"fornecedor_nome": string | null,"fornecedor_status": string,"importador_codigo": string,"importador_id": string,"importador_nome": string,"ja_e_nosso_fornecedor": boolean | null,"ncms_principais": NonNullable<Json>,"nota_geral": number | null,"pais": string | null,"participacao_embarques_pct": number | null,"participacao_valor_pct": number | null,"peso_total_kg": number | null,"primeiro_embarque": string | null,"qtd_embarques": number,"recalculada_em": string,"ultimo_embarque": string | null,"valor_total_usd": number | null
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
                    "classe": string,"embarques": number | null,"fornecedor_id": string,"fornecedor_nome": string | null,"fornecedor_status": string,"importador_codigo": string,"importador_id": string,"importador_nome": string,"importador_papel": string,"importadores_atendidos": number | null,"ultimo_embarque": string | null,"valor_usd": number | null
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
                },"vw_minhas_pendencias": {
                  Row: {
                    "canal": string,"fornecedor_id": string,"fornecedor_nome": string,"interacao_id": string,"proxima_acao": string | null,"proxima_acao_em": string | null,"resumo": string,"tenant_id": string,"vencida": boolean | null
                  }
                  ComputedFields: never
                  Relationships: [
                    {
      foreignKeyName: "interacao_fornecedor_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "fornecedor_exterior"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "interacao_fornecedor_fornecedor_id_fkey"
      columns: ["fornecedor_id"]
isOneToOne: false
      referencedRelation: "vw_fornecedor_resumo"
      referencedColumns: ["fornecedor_id"]
    },{
      foreignKeyName: "interacao_fornecedor_tenant_id_fkey"
      columns: ["tenant_id"]
isOneToOne: false
      referencedRelation: "tenants"
      referencedColumns: ["id"]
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
"alocar_item_pedido":
{ Args: { "item_id": string,"pedido_id": string,"quantidade": number }; Returns: number
                           },
"aprovar_despesa_parceiro":
{ Args: { "aprovado"?: boolean,"despesa_id": string,"motivo"?: string,"valor_aprovado"?: number }; Returns: undefined
                           },
"aprovar_numerario":
{ Args: { "aprovado"?: boolean,"motivo"?: string,"numerario_id": string,"valor_aprovado"?: number }; Returns: undefined
                           },
"audit_log_conteudo_canonico":
{ Args: { "r": Omit<Database["public"]['Tables']["audit_logs"]['Row'], Database["public"]['Tables']["audit_logs"]['ComputedFields']> }; Returns: string
                           },
"avancar_processo_por_evento":
{ Args: { "marco_codigo": string,"processo_id": string }; Returns: Json
                           },
"calcular_free_time":
{ Args: { "embarque_id": string }; Returns: undefined
                           },
"calcular_saude_processo":
{ Args: { "processo_id": string }; Returns: string
                           },
"cancelar_processo":
{ Args: { "motivo": string,"processo_id": string }; Returns: undefined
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
"comex_fase_aplicada":
{ Args: { "p_etapa": string,"p_fase": string }; Returns: boolean
                           },
"comex_marcar_etapa":
{ Args: { "p_etapa": string,"p_fase": string }; Returns: undefined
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
"confirmar_recebimento":
{ Args: { "itens"?: Json,"recebimento_id": string }; Returns: undefined
                           },
"criar_processo":
{ Args: { "dados": Json,"itens"?: Json }; Returns: string
                           },
"criar_processo_de_cotacao":
{ Args: { "cotacao_id": string }; Returns: string
                           },
"criar_processo_de_simulacao":
{ Args: { "simulacao_id": string }; Returns: string
                           },
"cron_watchdog":
{ Args: Record<PropertyKey, never>; Returns: undefined
                           },
"current_tenant_id":
{ Args: Record<PropertyKey, never>; Returns: string
                           },
"decidir_inspecao":
{ Args: { "inspecao_id": string,"liberar": boolean,"motivo"?: string,"parecer": string }; Returns: undefined
                           },
"decifrar_conta":
{ Args: { "p_cifra": string }; Returns: string
                           },
"desfazer_vinculo_cambio":
{ Args: { "motivo"?: string,"pagamento_id": string }; Returns: undefined
                           },
"duplicar_processo":
{ Args: { "processo_id": string }; Returns: string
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
"executar_conferencia_cruzada":
{ Args: { "processo_id": string,"tolerancia_pct"?: number }; Returns: number
                           },
"fechar_processo":
{ Args: { "processo_id": string }; Returns: string
                           },
"fornecedor_dado_bancario_ler":
{ Args: { "p_id": string }; Returns: {
              "ativo": boolean,"banco": string,"beneficiario": string,"beneficiario_confere_razao_social": boolean,"conta": string,"fornecedor_id": string,"id": string,"moeda_id": string,"pais_banco_id": string,"parceiro_id": string,"swift": string,"verificado": boolean,"verificado_em": string
            }[]
                           },
"gerar_codigo":
{ Args: { "prefixo": string }; Returns: string
                           },
"gerar_codigo_da_empresa":
{ Args: { "p_prefixo": string,"p_tenant_id": string }; Returns: string
                           },
"gerar_parcelas_pedido":
{ Args: { "pedido_id": string }; Returns: string[]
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
"instanciar_checklist_etapa":
{ Args: { "etapa_id": string,"processo_id": string }; Returns: number
                           },
"liberar_pagamento":
{ Args: { "justificativa"?: string,"pagamento_id": string }; Returns: undefined
                           },
"marcar_checklist_item":
{ Args: { "anexo_id"?: string,"item_id": string,"observacao"?: string,"status": string }; Returns: undefined
                           },
"mover_processo_etapa":
{ Args: { "de_etapa_id": string,"forcar"?: boolean,"justificativa"?: string,"origem"?: string,"para_etapa_id": string,"processo_id": string }; Returns: Json
                           },
"normalizar_nome_empresa":
{ Args: { "nome": string }; Returns: string
                           },
"parametro_fiscal_vigente":
{ Args: { "p_chave": string,"p_data"?: string }; Returns: number
                           },
"pausar_processo":
{ Args: { "motivo": string,"processo_id": string }; Returns: undefined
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
"propor_dado_bancario":
{ Args: { "p_banco": string,"p_beneficiario": string,"p_beneficiario_confere"?: boolean,"p_conta": string,"p_conta_iv": string,"p_endereco_banco"?: string,"p_fornecedor_id": string,"p_moeda_id": string,"p_pais_banco_id": string,"p_parceiro_id": string,"p_swift": string }; Returns: string
                           },
"ratear_custos_processo":
{ Args: { "processo_id": string,"tipo": string }; Returns: undefined
                           },
"recalcular_previsoes_processo":
{ Args: { "processo_id": string }; Returns: undefined
                           },
"recalcular_saldo_pedido":
{ Args: { "pedido_id": string }; Returns: Json
                           },
"registrar_atividade":
{ Args: { "detalhe"?: Json,"entidade_id": string,"entidade_tipo": string,"tipo": string,"titulo": string }; Returns: string
                           },
"registrar_envio_pagamento":
{ Args: { "dados"?: Json,"enviado_em"?: string,"pagamento_id": string,"swift_anexo_id": string }; Returns: undefined
                           },
"registrar_evento_rastreio":
{ Args: { "codigo": string,"dados"?: Json,"embarque_id": string,"ocorrido_em": string }; Returns: string
                           },
"registrar_marco":
{ Args: { "data"?: string,"marco_codigo": string,"origem"?: string,"processo_id": string }; Returns: undefined
                           },
"resolve_stale_system_error_alerts":
{ Args: Record<PropertyKey, never>; Returns: number
                           },
"retomar_processo":
{ Args: { "processo_id": string }; Returns: undefined
                           },
"rotina_fechar_dia":
{ Args: Record<PropertyKey, never>; Returns: undefined
                           },
"sugerir_riscos_processo":
{ Args: { "processo_id": string }; Returns: number
                           },
"tamanho_amostra_aql":
{ Args: { "nivel"?: string,"tamanho_lote": number }; Returns: Json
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
"validar_numero_conteiner":
{ Args: { "p_numero": string }; Returns: boolean
                           },
"validar_saida_etapa":
{ Args: { "processo_id": string }; Returns: Json
                           },
"verificar_conformidade_processo":
{ Args: { "processo_id": string }; Returns: Json
                           },
"verificar_conformidade_produto":
{ Args: { "produto_id": string }; Returns: Json
                           },
"verificar_dado_bancario":
{ Args: { "p_anexo_id"?: string,"p_id": string,"p_metodo": string }; Returns: undefined
                           },
"verificar_integridade_audit_logs":
{ Args: Record<PropertyKey, never>; Returns: {
              "detalhe": string,"primeiro_divergente": string,"sequencia_divergente": number,"situacao": string,"total_registros": number,"verificados_ate": number
            }[]
                           },
"vincular_cambio_pagamento":
{ Args: { "contrato_cambio_id": string,"pagamento_id": string,"valor_moeda"?: number }; Returns: number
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
