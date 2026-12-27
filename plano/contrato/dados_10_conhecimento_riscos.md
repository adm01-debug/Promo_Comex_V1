# Modelo de dados 10 — Conhecimento, riscos e orientação

O que faz o sistema carregar a experiência do setor: biblioteca de riscos com mitigação, manual por etapa, glossário, dicas no ponto de uso, lições aprendidas e decisões registradas. Leia antes `dados_00_convencoes.md`. Legenda em `dados_02_referencia.md`.

## Domínios

### dominio: categoria_risco
fornecedor | contrato | pagamento_cambio | producao | qualidade | embalagem_rotulagem | embarque_frete | documentos | licencas | despacho_aduaneiro | tributos_fiscal | logistica_interna | pos_venda | propriedade_intelectual | reputacao | planejamento

### dominio: categoria_artigo
manual_da_etapa | guia | tributos | logistica | fornecedores | conformidade | cambio | negociacao | modelo_de_documento | perguntas_frequentes

### dominio: categoria_termo
documento | logistica | aduana | tributos | cambio | qualidade | negociacao | sistema | orgao

### dominio: tipo_regra_alerta
prazo | permanencia_em_etapa | documento_faltando | divergencia | mudanca_de_data | limite | vencimento | evento_rastreio | custo | conformidade | inteligencia | seguranca

### dominio: status_alerta
aberto | reconhecido | em_tratamento | resolvido | ignorado | expirado

## Tabelas

### tabela: risco_catalogo
Biblioteca de riscos da importação, com o sinal de alerta, a mitigação e o controle que o sistema oferece. Carga inicial a partir de `pesquisa/06_riscos_conformidade_glossario.md`.
```
codigo             text NN UQ          -- RSC-001
categoria          text NN CK dom(categoria_risco)
etapa_codigo       text                -- etapa do Kanban em que costuma aparecer
titulo             text NN
como_acontece_md   text NN
sinal_de_alerta_md text NN
mitigacao_md       text NN
controle_no_sistema_md text            -- qual tela, regra ou lista de verificação cobre
probabilidade_padrao smallint NN CK 1..5
impacto_padrao     smallint NN CK 1..5
aplica_modais      text[] DF='{}'
aplica_modalidades text[] DF='{}'
aplica_quando      jsonb NN DF='{}'    -- condições: primeira compra do fornecedor, produto com bateria, valor acima de X...
regra_alerta_id    uuid FK→regra_alerta
fonte_url          text
ativo              boolean NN DF=true
```

### tabela: conhecimento_artigo
Manual da importação dentro do sistema, em markdown, ligado às etapas e às telas.
```
slug               text NN UQ
titulo             text NN
categoria          text NN CK dom(categoria_artigo)
resumo             text
corpo_md           text NN
etapa_codigo       text
aplica_modalidades text[] DF='{}'
tags               text[] DF='{}'
ordem              smallint
fontes             jsonb NN DF='[]'    -- [{titulo, url, conferido_em}]
publicado          boolean NN DF=true
revisado_em        date
revisado_por       uuid
busca              tsvector
IDX gin (busca) · IDX (categoria, ordem)
```

### tabela: glossario_termo
O linguajar do comércio exterior, com sigla, termo em inglês e definição em linguagem simples.
```
termo              text NN UQ
sigla              text
termo_en           text
termo_zh           text
definicao          text NN
exemplo            text
categoria          text NN CK dom(categoria_termo)
ver_tambem         text[] DF='{}'
artigo_id          uuid FK→conhecimento_artigo
busca              tsvector
IDX gin (busca) · IDX (sigla)
```

### tabela: dica_contextual
Dica curta mostrada no ponto de uso: em uma tela, em um campo ou em uma etapa.
```
chave              text NN UQ          -- ex.: processo.incoterm, etapa.despacho, simulador.icms
titulo             text
texto_md           text NN
artigo_id          uuid FK→conhecimento_artigo
glossario_termo_id uuid FK→glossario_termo
gravidade          text CK dom(severidade) DF='informativa'
ativo              boolean NN DF=true
```

### tabela: regra_alerta
Regras do motor de alertas. Cada regra tem parâmetros ajustáveis e pode ser ligada ou desligada. As regras são avaliadas por rotina agendada ou na hora do evento.
```
codigo             text NN UQ          -- FREE_TIME_VENCENDO, ETA_MUDOU, DOC_OBRIGATORIO_FALTANDO, LICENCA_VENCENDO, PAGAMENTO_VENCENDO, PARADO_NA_ETAPA, CARGA_SEM_DECLARACAO, DECLARACAO_SEM_DESEMBARACO, RISCO_ABANDONO, DADO_BANCARIO_ALTERADO, RADAR_PERTO_DO_LIMITE, NUMERARIO_ACIMA_DO_PREVISTO, FORNECEDOR_NOVO_DETECTADO...
nome               text NN
descricao_md       text NN
tipo               text NN CK dom(tipo_regra_alerta)
gatilho            text NN CK in ('agendado','evento')
evento_origem      text                -- nome do evento de domínio, quando gatilho = evento
parametros         jsonb NN DF='{}'    -- ex.: {"dias_antes": [7,3,1]}
severidade         text NN CK dom(severidade)
canais             text[] NN DF='{sistema}' -- sistema, email, whatsapp, tarefa
papeis_destino     text[] NN DF='{responsavel}'
avisa_externos     boolean NN DF=false
cria_ocorrencia    boolean NN DF=false
cria_tarefa        boolean NN DF=false
orientacao_md      text                -- o que fazer ao receber este alerta
ativo              boolean NN DF=true
```

### tabela: alerta
Cada aviso gerado por uma regra para uma entidade. A chave de deduplicação impede aviso repetido. Regra com vários limiares (7, 3 e 1 dia) gera um alerta por limiar. Alerta conta como aberto nas situações `aberto`, `reconhecido` e `em_tratamento`. Os alertas do mesmo processo no mesmo dia saem em um aviso só para cada pessoa.
```
regra_id           uuid NN FK→regra_alerta
entidade_tipo      text NN
entidade_id        uuid NN
processo_id        uuid FK→processo_importacao
severidade         text NN CK dom(severidade)
titulo             text NN
mensagem           text NN
dados              jsonb NN DF='{}'
chave_dedup        text NN UQ          -- regra|entidade|marco (ex.: FREE_TIME_VENCENDO|conteiner:uuid|D-3)
status             text NN CK dom(status_alerta) DF='aberto'
responsavel_id     uuid
vence_em           timestamptz
renovado_em        timestamptz         -- regra diária não cria linha nova: renova esta data e os dados (dias, valor acumulado)
reconhecido_por    uuid
reconhecido_em     timestamptz
resolvido_em       timestamptz
resolucao          text
ocorrencia_id      uuid FK→ocorrencia
adiado_ate         date                -- alerta adiado some das listas até esta data
motivo_adiamento   text
IDX (status, severidade) · IDX (processo_id) · IDX (responsavel_id, status)
```

### tabela: licao_aprendida
```
processo_id        uuid FK→processo_importacao
ocorrencia_id      uuid FK→ocorrencia
fornecedor_id      uuid FK→fornecedor_exterior
categoria          text NN CK dom(categoria_risco)
o_que_aconteceu_md text NN
o_que_fazer_diferente_md text NN
virou_item_de_checklist boolean NN DF=false
kanban_item_modelo_id uuid FK→kanban_etapa_item_modelo
registrada_por     uuid NN
```

### tabela: decisao_registro
Decisões de negócio e de arquitetura com o contexto, as opções e o motivo. Evita rediscutir o que já foi decidido.
```
codigo             text NN UQ          -- DEC-0001
tipo               text NN CK in ('negocio','operacao','fiscal','arquitetura','fornecedor')
titulo             text NN
contexto_md        text NN
opcoes_md          text NN
decisao_md         text NN
consequencias_md   text
decidida_por       text NN
decidida_em        date NN
revisar_em         date
substitui_id       uuid FK→decisao_registro
entidade_tipo      text
entidade_id        uuid
status             text NN CK in ('proposta','vigente','substituida','revogada') DF='vigente'
```

### tabela: assistente_consulta
Perguntas feitas ao assistente do sistema e as respostas, com as fontes usadas. Serve para auditar o que a IA respondeu.
```
usuario_id         uuid NN
pergunta           text NN
contexto_tipo      text                -- tela ou entidade de onde a pergunta saiu
contexto_id        uuid
resposta_md        text
fontes             jsonb NN DF='[]'    -- artigos, termos, registros usados
modelo             text
tokens_entrada     integer
tokens_saida       integer
custo_usd          numeric(10,6)
avaliacao          smallint CK in (-1, 1)
IDX (usuario_id, created_at desc)
```
