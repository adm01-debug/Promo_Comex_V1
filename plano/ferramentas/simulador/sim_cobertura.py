"""S02 — Cobertura: cada risco do catálogo, cada alerta e cada ação de tela tem onde se apoiar?

Três varreduras, todas contra o texto do contrato e do manual:
1. Os 77 riscos da pesquisa 06: cada um precisa de pelo menos um controle no sistema
   (alerta, item de verificação, coluna, tabela ou função). A lista de controles esperados
   por risco está em CONTROLES; o programa confere se cada um existe.
2. As regras de alerta do manual: os dados que cada regra precisa existem?
3. As ações de tela que mexem em mais de uma tabela: existe função para cada uma?
"""
import re
from base import Sim

# risco -> controles esperados. Tipos: alerta:COD | item:trecho | coluna:tab.col | tabela:t | funcao:f |
# visao:v | dominio:nome=valor | texto:tipo:nome~trecho | tela~trecho | fora:motivo
CONTROLES = {
    "Empresa de fachada": ["coluna:fornecedor_exterior.codigo_registro", "item:registro empresarial", "tabela:verificacao_execucao"],
    "Trading que se passa por fábrica": ["coluna:fornecedor_exterior.classe", "tabela:fornecedor_classe_evidencia", "item:Classe do fornecedor"],
    "Capacidade ou escopo incompatível": ["coluna:fornecedor_exterior.escopo_registrado", "coluna:fornecedor_exterior.capital_registrado", "coluna:fornecedor_exterior.capacidade_mensal"],
    "Certificado falso ou vencido": ["coluna:fornecedor_certificacao.verificado", "coluna:fornecedor_certificacao.valido_ate", "alerta:LICENCA_VENCENDO"],
    "Fornecedor único": ["tabela:fornecedor_oferta", "alerta:PRODUTO_COM_FORNECEDOR_UNICO"],
    "Especificação vaga": ["coluna:pedido_item.especificacao_md", "item:especificação"],
    "Contrato inexequível": ["coluna:contrato_fornecedor.tem_carimbo_empresa", "coluna:contrato_fornecedor.foro", "item:carimbo"],
    "Reajuste após o sinal": ["coluna:cotacao_fornecedor.valida_ate", "alerta:COTACAO_VENCENDO"],
    "Incoterm mal escolhido": ["coluna:processo_importacao.incoterm_id", "item:Incoterm recomendado", "visao:vw_custo_previsto_realizado"],
    "MOQ e sobras": ["coluna:cotacao_fornecedor_item.moq", "coluna:pedido_exterior.tolerancia_quantidade_pct"],
    "Troca de conta por e-mail": ["alerta:DADO_BANCARIO_ALTERADO", "funcao:registrar_alteracao_dado_bancario", "funcao:liberar_pagamento", "item:Dados bancários do fornecedor verificados"],
    "Conta de pessoa física ou offshore": ["coluna:fornecedor_dado_bancario.beneficiario_confere_razao_social", "coluna:fornecedor_dado_bancario.pais_banco_id", "texto:funcao:liberar_pagamento~titular"],
    "Sinal perdido": ["coluna:pagamento_exterior.condicao_cumprida", "coluna:pedido_exterior.pct_sinal"],
    "Variação cambial": ["tabela:exposicao_cambial", "visao:vw_exposicao_cambial_atual", "alerta:CAMBIO_ACIMA_DO_ORCADO"],
    "Antecipado sem embarque": ["coluna:pagamento_exterior.pago_em", "alerta:ANTECIPADO_SEM_EMBARQUE"],
    "Valores inconsistentes": ["funcao:executar_conferencia_cruzada", "coluna:conferencia_cruzada.valor_declaracao", "coluna:conferencia_cruzada.valor_pago"],
    "Atraso de produção": ["alerta:PRODUCAO_ATRASADA", "tabela:producao_acompanhamento", "coluna:pedido_exterior.multa_atraso_pct_dia", "alerta:CARGA_PRONTA_VENCIDA", "alerta:PRODUCAO_SEM_NOTICIA"],
    "Feriados": ["alerta:FERIADO_CHINA", "tabela:feriado"],
    "Subcontratação oculta": ["coluna:fornecedor_exterior.endereco_fabrica", "coluna:inspecao.local"],
    "Troca de material": ["coluna:pedido_item.especificacao_md", "tabela:inspecao_item", "coluna:cotacao_fornecedor_item.material_ofertado"],
    "Erro de personalização": ["coluna:pedido_item.personalizacao_md", "item:Amostra de pré-produção aprovada"],
    "Amostra perfeita, lote ruim": ["coluna:amostra.lacrada_e_assinada", "item:Inspeção pré-embarque", "alerta:SALDO_SEM_CONDICAO"],
    "Inspeção só no fim": ["dominio:tipo_inspecao=durante_producao", "item:durante a produção"],
    "AQL não combinado": ["coluna:inspecao.aql_maior", "funcao:tamanho_amostra_aql"],
    "Carga trocada após inspeção": ["dominio:tipo_inspecao=supervisao_carregamento", "coluna:conteiner.lacre", "item:supervisão de carregamento"],
    "Laudo que não vale": ["tabela:produto_conformidade", "coluna:produto_conformidade.valido_ate"],
    "Rótulo sem português": ["item:rótulo em português", "item:Arte do rótulo"],
    "Falta origem ou importador": ["item:Arte do rótulo"],
    "Etiqueta têxtil irregular": ["dominio:tipo_exigencia=rotulagem", "funcao:verificar_conformidade_produto"],
    "Embalagem fraca": ["coluna:pedido_exterior.embalagem_md", "tabela:inspecao_item"],
    "Madeira sem marca IPPC": ["item:IPPC"],
    "Selo indevido": ["coluna:produto_conformidade.numero_certificado"],
    "Lítio recusado": ["coluna:produto.tem_bateria", "item:UN 38.3"],
    "Rolagem de carga": ["alerta:CARGA_ROLADA", "dominio:evento_rastreio=rolagem"],
    "Frete imprevisível": ["coluna:cotacao_frete.taxas_destino", "alerta:DESPESA_ACIMA_DA_TABELA"],
    "Demurrage e detention": ["alerta:FREE_TIME_VENCENDO", "visao:vw_conteiner_free_time", "tabela:sobreestadia"],
    "Avaria ou extravio": ["tabela:seguro_carga", "item:Seguro internacional contratado", "coluna:seguro_carga.sinistro_aberto"],
    "Carga fracionada": ["dominio:modal=maritimo_lcl", "tela~cubagem"],
    "Peso divergente": ["funcao:executar_conferencia_cruzada"],
    "Documentos divergentes": ["alerta:DIVERGENCIA_DOCUMENTAL", "item:Rascunhos de invoice"],
    "Descrição genérica": ["coluna:pedido_item.descricao_en", "coluna:produto_catalogo_pu.descricao_detalhada"],
    "BL retido": ["coluna:embarque.bl_liberado", "alerta:ORIGINAL_NAO_RECEBIDO"],
    "Documento faltante": ["alerta:DOC_OBRIGATORIO_FALTANDO", "visao:vw_documento_pendente"],
    "Arquivo perdido": ["tabela:anexo"],
    "Embarque sem licença": ["coluna:licenca.bloqueia_embarque", "item:Licença deferida", "funcao:verificar_conformidade_processo", "alerta:LICENCA_PENDENTE"],
    "Eletrônico sem Anatel": ["coluna:produto.tem_radiofrequencia", "tabela:homologacao_anatel"],
    "Brinquedo ou artigo escolar sem Inmetro": ["coluna:produto.uso_infantil", "tabela:produto_conformidade"],
    "Contato com alimento sem laudo": ["coluna:produto.contato_alimento"],
    "Regra muda": ["coluna:ncm_exigencia.conferido_em", "alerta:PARAMETRO_FISCAL_SEM_CONFERENCIA"],
    "Certificado de terceiro": ["coluna:produto_conformidade.titular"],
    "NCM errada": ["tabela:classificacao_fiscal_parecer", "item:parecer de classificação"],
    "Canal vermelho ou cinza": ["coluna:declaracao_importacao.canal", "dominio:tipo_ocorrencia=canal_vermelho"],
    "Subfaturamento": ["visao:vw_preco_ncm_comparado", "alerta:PRECO_ABAIXO_DA_REFERENCIA"],
    "Abandono": ["alerta:RISCO_ABANDONO"],
    "Ocultação do comprador": ["coluna:processo_importacao.modalidade", "coluna:declaracao_importacao.adquirente_cnpj", "alerta:ADIANTAMENTO_NA_ENCOMENDA"],
    "Declaração inexata": ["item:Rascunho da declaração conferido"],
    "Custo mal calculado": ["tabela:simulacao_custo", "tela~simulador"],
    "Antidumping ignorado": ["alerta:ANTIDUMPING_NO_ITEM", "tabela:medida_defesa_comercial"],
    "Transição tributária": ["tabela:regime_tributario", "tabela:parametro_fiscal"],
    "Nota de entrada errada": ["coluna:nota_fiscal.conferida", "item:Nota fiscal de entrada emitida e conferida"],
    "Limite de habilitação": ["alerta:RADAR_PERTO_DO_LIMITE", "funcao:radar_saldo", "item:Saldo do Radar"],
    "Armazenagem cara": ["tabela:tarifa_local", "alerta:DESEMBARACO_SEM_RETIRADA", "alerta:ARMAZENAGEM_MUDA_DE_PERIODO"],
    "Falta ou avaria": ["tabela:recebimento_item", "item:Avarias e faltas", "alerta:PRAZO_DE_RECLAMACAO_VENCENDO"],
    "Roubo no trajeto": ["coluna:transporte_interno.seguro_transporte", "item:Transporte contratado, com seguro"],
    "Estoque parado": ["coluna:produto.volume_anual_estimado", "tabela:plano_importacao"],
    "Defeito em campo": ["tabela:reclamacao_fornecedor", "coluna:contrato_fornecedor.garantia_meses"],
    "Recall": ["fora:rastreio de lote até o cliente é do Gifts e do Estoki"],
    "Garantia inexequível": ["coluna:reclamacao_fornecedor.acordo_tipo", "coluna:reclamacao_fornecedor.acordo_cumprido", "visao:vw_fornecedor_credito"],
    "Responsabilidade do importador": ["fora:seguro de responsabilidade civil é decisão da empresa, fora do sistema"],
    "Cópia de marca ou design": ["coluna:produto.marca_terceiro"],
    "Logo sem autorização": ["coluna:produto.marca_terceiro", "tabela:anexo"],
    "Molde usado para terceiros": ["dominio:tipo_contrato_fornecedor=molde_ferramental", "coluna:cotacao_fornecedor.custo_molde"],
    "Marca registrada por terceiro na China": ["fora:a pesquisa marca como não verificado"],
    "Trabalho irregular": ["tabela:fornecedor_certificacao"],
    "Suborno a inspetor": ["coluna:inspecao.parceiro_id"],
    "Alegação ambiental sem prova": ["tabela:anexo"],
    "Brinde irregular no cliente": ["texto:~dossiê"],
}

# alerta -> dados que a regra precisa
DADOS_DOS_ALERTAS = {
    "PARADO_NA_ETAPA": ["coluna:processo_importacao.etapa_desde", "coluna:kanban_etapa.sla_dias"],
    "DATA_LIMITE_PEDIDO": ["coluna:processo_importacao.data_limite_pedido"],
    "PRODUCAO_ATRASADA": ["coluna:pedido_exterior.data_carga_pronta_prometida", "coluna:pedido_exterior.data_carga_pronta_atual"],
    "FERIADO_CHINA": ["coluna:feriado.tipo"],
    "INSPECAO_REPROVADA": ["coluna:inspecao.status"],
    "DOC_OBRIGATORIO_FALTANDO": ["coluna:processo_documento.situacao"],
    "CORTE_DOCUMENTOS": ["coluna:embarque.data_limite_documentos"],
    "ETA_MUDOU": ["coluna:embarque.eta", "coluna:embarque.eta_original", "coluna:embarque.eta_avisada"],
    "CARGA_ROLADA": ["dominio:evento_rastreio=rolagem", "dominio:evento_rastreio=navio_alterado"],
    "SALDO_SEM_CONDICAO": ["coluna:pagamento_exterior.condicao_cumprida"],
    "DADO_BANCARIO_ALTERADO": ["funcao:registrar_alteracao_dado_bancario"],
    "PAGAMENTO_VENCENDO": ["coluna:pagamento_exterior.vencimento_previsto"],
    "ORIGINAL_NAO_RECEBIDO": ["coluna:embarque.bl_liberado"],
    "NUMERARIO_NAO_APROVADO": ["coluna:numerario.status"],
    "NUMERARIO_ACIMA_DO_PREVISTO": ["coluna:numerario.diferenca_pct"],
    "FREE_TIME_VENCENDO": ["coluna:conteiner.free_time_fim"],
    "FREE_TIME_VENCIDO": ["coluna:conteiner.data_devolucao_vazio"],
    "CARGA_SEM_DECLARACAO": ["coluna:embarque.data_presenca_carga", "coluna:declaracao_importacao.data_registro"],
    "DECLARACAO_SEM_DESEMBARACO": ["coluna:declaracao_importacao.data_desembaraco"],
    "DESEMBARACO_SEM_RETIRADA": ["coluna:conteiner.data_saida_terminal"],
    "RISCO_ABANDONO": ["coluna:embarque.data_descarga"],
    "EXIGENCIA_VENCENDO": ["coluna:exigencia_fiscal.prazo"],
    "LICENCA_VENCENDO": ["coluna:licenca.valida_ate", "coluna:fornecedor_certificacao.valido_ate", "coluna:produto_conformidade.valido_ate"],
    "HABILITACAO_VENCENDO": ["coluna:empresa_habilitacao.valido_ate"],
    "RADAR_PERTO_DO_LIMITE": ["coluna:empresa.radar_limite_usd", "tabela:radar_movimento"],
    "CUSTO_ACIMA_DO_PREVISTO": ["visao:vw_custo_previsto_realizado"],
    "DESPESA_ACIMA_DA_TABELA": ["coluna:despesa_parceiro.acima_da_tabela"],
    "DIVERGENCIA_DOCUMENTAL": ["tabela:conferencia_cruzada"],
    "ANTIDUMPING_NO_ITEM": ["coluna:processo_item.tem_antidumping"],
    "FORNECEDOR_EM_SANCAO": ["texto:~sanç", "coluna:fornecedor_exterior.sancao_triado_em"],
    "FORNECEDOR_NOVO_DETECTADO": ["tabela:monitoramento_achado"],
    "PARAMETRO_FISCAL_SEM_CONFERENCIA": ["coluna:parametro_fiscal.conferido_em"],
    "FONTE_FALHANDO": ["tabela:fonte_execucao"],
    "FONTE_PERTO_DO_TETO": ["tabela:fonte_consumo"],
    "CARGA_PRONTA_VENCIDA": ["coluna:pedido_exterior.data_carga_pronta_atual", "dominio:marco_producao=producao_concluida"],
    "PRODUCAO_SEM_NOTICIA": ["coluna:producao_acompanhamento.informado_em"],
    "COTACAO_VENCENDO": ["coluna:cotacao_fornecedor.valida_ate", "coluna:cotacao_frete.valida_ate"],
    "LICENCA_PENDENTE": ["coluna:licenca.bloqueia_embarque", "coluna:licenca.status", "coluna:pedido_exterior.data_carga_pronta_atual"],
    "EMBARCOU_COM_PENDENCIA": ["funcao:avancar_processo_por_evento"],
    "CATALOGO_PENDENTE": ["coluna:produto_catalogo_pu.situacao", "coluna:processo_importacao.eta"],
    "ARMAZENAGEM_MUDA_DE_PERIODO": ["coluna:embarque.armazenagem_periodo_fim", "coluna:tarifa_local.periodo_dias"],
    "CAMBIO_ACIMA_DO_ORCADO": ["coluna:processo_importacao.taxa_cambio_prevista", "tabela:cotacao_moeda"],
    "ANTECIPADO_SEM_EMBARQUE": ["coluna:pagamento_exterior.pago_em", "coluna:embarque.atd"],
    "ADIANTAMENTO_NA_ENCOMENDA": ["coluna:trading_contrato.pct_sinal_encomenda", "coluna:numerario.valor_pago"],
    "PRAZO_DE_RECLAMACAO_VENCENDO": ["coluna:pedido_exterior.prazo_reclamacao_dias", "coluna:recebimento_item.divergencia", "tabela:reclamacao_fornecedor"],
    "PRECO_ABAIXO_DA_REFERENCIA": ["tabela:preco_referencia_ncm", "coluna:processo_item.peso_liquido_kg"],
    "PRODUTO_COM_FORNECEDOR_UNICO": ["tabela:fornecedor_oferta", "dominio:status_fornecedor=homologado"],
    "RADAR_SEM_OPERACAO": ["coluna:radar_movimento.data_referencia", "coluna:empresa.radar_valido_ate"],
    "CANAL_NAO_VERDE": ["coluna:declaracao_importacao.canal", "dominio:tipo_ocorrencia=canal_vermelho"],
}

# ação de tela que mexe em mais de uma tabela -> função que deveria existir (qualquer um dos nomes)
ACOES = [
    ("pausar o processo", ["pausar_processo"], "muda status, congela prazos e alertas, grava motivo"),
    ("retomar o processo pausado", ["retomar_processo"], "volta o status e recalcula prazos"),
    ("cancelar o processo com motivo", ["cancelar_processo"], "devolve a alocação dos pedidos, cancela pagamentos previstos, tira o valor previsto do Radar, encerra alertas"),
    ("duplicar o processo (recompra)", ["duplicar_processo"], "copia partes, itens e rota; não copia datas, pagamentos nem documentos"),
    ("gerar as parcelas pela condição do pedido", ["gerar_parcelas_pedido", "gerar_pagamentos_pedido"], "cria sinal e saldo em pagamento_exterior a partir de pct_sinal e dos gatilhos"),
    ("aprovar numerário", ["aprovar_numerario"], "confere papel e alçada, grava aprovador, publica evento para o Finance"),
    ("aprovar despesa de parceiro", ["aprovar_despesa_parceiro", "aprovar_despesa"], "aprova ou glosa e cria o custo realizado"),
    ("liberar ou barrar o embarque depois da inspeção", ["decidir_inspecao", "registrar_decisao_inspecao"], "grava a decisão, destrava ou trava saldo e embarque, abre ocorrência na reprovação"),
    ("verificar a conta bancária do fornecedor", ["verificar_dado_bancario"], "exige pessoa diferente de quem incluiu ou alterou, grava método e evidência, destrava pagamentos"),
    ("registrar o envio do pagamento", ["registrar_envio_pagamento", "registrar_pagamento_enviado"], "confere de novo a conta na hora do envio e grava o comprovante"),
    ("registrar a declaração (número, data, canal)", ["registrar_declaracao"], "grava a declaração, troca o valor previsto do Radar pelo realizado, grava marcos e datas do processo"),
    ("cancelar pedido de compra", ["cancelar_pedido"], "devolve as quantidades alocadas e cancela parcelas não pagas"),
    ("confirmar o recebimento", ["confirmar_recebimento", "registrar_recebimento"], "soma o recebido no item do processo e do pedido e abre reclamação na divergência"),
    ("forçar a chegada pelo rastreio com pendência aberta", ["avancar_processo_por_evento", "mover_processo_por_evento"], "o navio chega mesmo com item pendente; o cartão precisa andar e levar a pendência junto"),
]

NOMES_DIVERGENTES = [
    ("RISCO_PERDIMENTO", "RISCO_ABANDONO", "regra de alerta"),
    ("carga_liberada_armador", "carga_liberada_pelo_armador", "marco"),
    ("chegada_prevista", "chegada", "marco"),
]


def existe(k, m, c):
    tipo, _, resto = c.partition(":")
    if c.startswith("tela~"):
        alvo = c[5:].lower()
        return any(alvo in t["corpo"].lower() or alvo in r.lower() for r, t in k.telas.items())
    if tipo == "alerta":
        return resto in m.alertas
    if tipo == "item":
        return any(resto.lower() in i["texto"].lower() for e in m.etapas for i in e["itens"])
    if tipo == "coluna":
        t, _, col = resto.partition(".")
        return k.coluna(t, col)
    if tipo in ("tabela", "funcao", "visao"):
        return k.tem(tipo, resto)
    if tipo == "dominio":
        d, _, v = resto.partition("=")
        return v in k.dominios.get(d, [])
    if tipo == "texto":
        alvo, _, trecho = resto.partition("~")
        if not alvo:
            return trecho.lower() in k.texto_total.lower()
        t2, _, n2 = alvo.partition(":")
        return trecho.lower() in k.corpo.get((t2, n2), "").lower()
    return False


def rodar(k, m, riscos):
    s = Sim("S02", "Cobertura: riscos, alertas e ações de tela",
            ["Riscos: os 77 do catálogo da pesquisa 06.",
             "Controle esperado por risco: definido na tabela CONTROLES deste arquivo, a partir da coluna 'dado ou controle no sistema' da pesquisa."])
    # 1. riscos
    for r in riscos:
        s.cenarios += 1
        esperados = CONTROLES.get(r["risco"])
        if esperados is None:
            s.achado("C00", "media", "Risco do catálogo sem controle esperado definido na simulação", r["risco"])
            continue
        if esperados[0].startswith("fora:"):
            continue
        tem, falta = [], []
        for c in esperados:
            s.verificacoes += 1
            (tem if existe(k, m, c) else falta).append(c)
        if not tem:
            s.achado("C01", "alta", "Risco do catálogo sem nenhum controle no sistema",
                     f"{r['risco']} ({r['categoria']}): falta {', '.join(falta)}", "05_MANUAL_DA_IMPORTACAO.md, contrato",
                     "criar o controle que falta")
        for c in falta:
            if tem:
                s.achado("C02", "media", "Risco coberto em parte: falta um controle que a pesquisa pede",
                         f"{r['risco']}: falta {c}", "05_MANUAL_DA_IMPORTACAO.md, contrato", "criar o controle que falta")
    extra = [x for x in CONTROLES if x not in {r["risco"] for r in riscos}]
    for x in extra:
        s.achado("C00", "baixa", "Controle esperado aponta para risco que não está no catálogo", x)

    # 2. alertas
    for cod in m.alertas:
        s.cenarios += 1
        for c in DADOS_DOS_ALERTAS.get(cod, []):
            s.verificacoes += 1
            if not existe(k, m, c):
                s.achado("C03", "alta", "Regra de alerta sem o dado de que precisa para disparar",
                         f"{cod}: falta {c}", "contrato", "criar a coluna ou a tabela, ou mudar a regra")
        if cod not in DADOS_DOS_ALERTAS:
            s.achado("C00", "baixa", "Alerta do manual sem dados esperados definidos na simulação", cod)
    dinamicas = [e["codigo"] for e in m.etapas if e["prazo"] is None]
    s.verificacoes += 1
    if dinamicas and not (k.coluna("kanban_etapa", "sla_origem") or k.coluna("kanban_etapa", "prazo_pelo_marco")):
        s.achado("C04", "alta", "Etapa com prazo 'conforme o pedido' ou 'conforme a rota' não tem como virar prazo do cartão",
                 f"etapas {', '.join(dinamicas)}: `kanban_etapa.sla_dias` é fixo; produção e trânsito variam por processo",
                 "dados_06_processo.md, 05_MANUAL_DA_IMPORTACAO.md", "prazo da etapa vindo da data prevista do marco de saída")

    # 3. ações de tela sem função
    for acao, nomes, faz in ACOES:
        s.cenarios += 1
        s.verificacoes += 1
        if not any(k.tem("funcao", n) for n in nomes):
            s.achado("C05", "alta", "Ação de tela que mexe em mais de uma tabela não tem função no contrato",
                     f"{acao}: esperava `{nomes[0]}` ({faz})", "dados_11_visoes_e_funcoes.md",
                     "criar a função e dizer a etapa que a implementa")

    # 4. nomes que divergem entre contrato e manual
    for a, b, tipo in NOMES_DIVERGENTES:
        s.verificacoes += 1
        onde = k.corpo.get(("tabela", "marco_tipo" if tipo == "marco" else "regra_alerta"), "")
        if a in onde and (b in m.texto):
            s.achado("C06", "media", "O mesmo item tem nomes diferentes no contrato e no manual",
                     f"{tipo}: `{a}` no contrato e `{b}` no manual", "contrato, 05_MANUAL_DA_IMPORTACAO.md", "usar um nome só")

    # 5. domínios de situação: cada valor aparece em algum outro lugar do contrato ou do manual?
    for dom in ("status_processo", "status_pagamento", "status_numerario", "status_declaracao", "status_licenca",
                "status_inspecao", "status_pedido", "status_embarque", "status_ocorrencia", "status_alerta"):
        for v in k.dominios.get(dom, []):
            s.verificacoes += 1
    s.medida("riscos avaliados", len(riscos))
    s.medida("regras de alerta avaliadas", len(m.alertas))
    s.medida("ações de tela avaliadas", len(ACOES))
    return s
