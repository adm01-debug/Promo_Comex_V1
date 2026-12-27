"""S01 — Acesso: cada papel abre cada tela. O dado que a tela pede chega?

Para cada tela do contrato, cada papel que a tela admite e cada tabela, visão ou função que
a tela diz ler, confere se a regra de permissão (plano/contrato/permissoes.md) deixa aquele
papel ler. As visões são `security_invoker`: quem consulta precisa poder ler as tabelas de base.
"""
from base import Sim
from contrato import PAPEIS

# Tabelas de base de cada visão: a primeira lista é a essencial (sem ela a visão volta vazia);
# a segunda é a parte opcional (sem ela falta um pedaço). Vem da descrição de cada visão.
BASE_DAS_VISOES = {
    "vw_kanban_processo": (["processo_importacao", "kanban_etapa"], ["fornecedor_exterior", "alerta", "etiqueta_vinculo"]),
    "vw_processo_resumo": (["processo_importacao"], ["processo_item", "custo_lancamento", "processo_marco"]),
    "vw_processo_publico": (["processo_importacao"], ["processo_marco", "embarque", "processo_documento"]),
    "vw_processo_prazos": ([], ["processo_checklist_item", "embarque", "pagamento_exterior", "licenca", "exigencia_fiscal", "numerario", "conteiner"]),
    "vw_painel_contadores": (["processo_importacao"], ["embarque", "licenca", "exigencia_fiscal", "alerta", "pagamento_exterior", "conteiner"]),
    "vw_excecoes": ([], ["alerta", "ocorrencia"]),
    "vw_minhas_pendencias": ([], ["processo_checklist_item", "processo_documento", "pagamento_exterior", "despesa_parceiro", "numerario", "resolucao_entidade_fila", "alerta"]),
    "vw_pedido_saldo": (["pedido_exterior", "pedido_item"], ["processo_item", "producao_acompanhamento"]),
    "vw_embarque_rastreio": (["embarque"], ["rastreio_evento", "conteiner"]),
    "vw_conteiner_free_time": (["conteiner", "embarque"], []),
    "vw_documento_pendente": (["processo_documento", "documento_tipo"], []),
    "vw_pagamento_agenda": (["pagamento_exterior"], ["fornecedor_exterior", "inspecao"]),
    "vw_fluxo_caixa_previsto": ([], ["pagamento_exterior", "numerario", "custo_lancamento"]),
    "vw_custo_previsto_realizado": (["custo_lancamento"], []),
    "vw_radar_uso": (["empresa", "radar_movimento"], ["processo_importacao"]),
    "vw_exposicao_cambial_atual": (["pagamento_exterior"], ["contrato_cambio", "cotacao_moeda"]),
    "vw_importador_resumo": (["importador_nacional"], ["importador_cnpj", "relacao_comercial", "monitoramento_achado"]),
    "vw_importador_fornecedores": (["relacao_comercial", "fornecedor_exterior"], []),
    "vw_matriz_importador_fornecedor": (["relacao_comercial"], []),
    "vw_fornecedor_resumo": (["fornecedor_exterior"], ["fornecedor_contato", "fornecedor_perfil_plataforma", "relacao_comercial", "cotacao_fornecedor", "pedido_exterior", "processo_importacao"]),
    "vw_fornecedor_placar": (["fornecedor_exterior"], ["pedido_exterior", "inspecao", "reclamacao_fornecedor", "fornecedor_avaliacao"]),
    "vw_cotacao_comparativo": (["rfq", "cotacao_fornecedor", "cotacao_fornecedor_item"], ["fornecedor_exterior"]),
    "vw_preco_ncm_comparado": (["preco_referencia_ncm"], ["embarque_registro"]),
    "vw_fonte_saude": (["fonte_dados"], ["fonte_execucao", "fonte_consumo", "fonte_item_bruto"]),
    "vw_lead_time_etapa": (["processo_etapa_historico"], []),
    "vw_economia_importacao": (["fechamento_processo"], ["processo_item", "produto"]),
}

# Tabelas com preço de compra ou custo, que leitor e assistente não devem ver (permissoes.md, G14).
TABELAS_COM_VALOR = ["processo_importacao", "processo_item", "pedido_exterior", "pedido_item"]

EXTERNOS = ("supabase.", "TasksModule", "comex")


def rodar(k):
    s = Sim("S01", "Acesso: cada papel em cada tela",
            ["Visões são `security_invoker = true`: valem as políticas das tabelas de base.",
             "As tabelas de base de cada visão vêm da descrição da visão no contrato."])
    kit = {t for t, a in k.itens["tabela"].items() if a == "dados_01_base_e_transversais.md" and t not in k.grupo_de}

    # visões que dependem de tabela sem política de leitura
    for v, (ess, opc) in BASE_DAS_VISOES.items():
        if not k.tem("visao", v):
            s.achado("A00", "media", "Visão usada na simulação não existe no contrato", v)
            continue
        if "visão com dono" in k.corpo[("visao", v)].lower():
            continue   # exceção declarada no contrato: a visão tem dono e devolve só o que o bloco dela diz
        for t in ess + opc:
            g = k.grupo_de.get(t)
            if g and not k.grupos[g]["le"]:
                s.achado("A03", "alta", "Visão lê tabela de infraestrutura, que ninguém pode ler: o trecho volta sempre vazio",
                         f"{v} lê {t} ({g})", "dados_11_visoes_e_funcoes.md, permissoes.md",
                         "tirar a tabela da visão e trazer o número por função, ou declarar a visão como exceção com dono definido")

    for rota, t in k.telas.items():
        if t["papeis"] is None:
            continue
        s.cenarios += len(t["papeis"])
        for ref in t["refs"]:
            if ref.startswith(EXTERNOS) or "." in ref:
                continue
            papeis_do_dado = t["so"].get(ref, t["papeis"])
            if k.tem("visao", ref) and "visão com dono" in k.corpo[("visao", ref)].lower():
                s.verificacoes += len(papeis_do_dado)
                continue
            if k.tem("visao", ref):
                ess, opc = BASE_DAS_VISOES.get(ref, ([], []))
                alvos = [(x, True) for x in ess] + [(x, False) for x in opc]
            elif k.tem("tabela", ref):
                alvos = [(ref, True)]
            elif k.tem("funcao", ref) or k.tem("borda", ref):
                s.verificacoes += 1
                continue
            else:
                s.verificacoes += 1
                s.achado("A06", "media", "Tela cita dado que não existe no contrato", f"{rota}: `{ref}`", t["arquivo"],
                         "corrigir o nome na tela ou criar o item no contrato")
                continue
            for tab, essencial in alvos:
                g = k.grupo_de.get(tab)
                if tab in kit or g is None:
                    continue
                for papel in sorted(papeis_do_dado):
                    s.verificacoes += 1
                    if papel not in k.grupos[g]["le"] and k.grupos[g]["le"]:
                        if essencial:
                            s.achado("A01", "alta", "Papel admitido na tela não pode ler o dado principal dela: a tela abre vazia",
                                     f"{rota}: {papel} não lê {tab} ({g})" + (f" via {ref}" if ref != tab else ""),
                                     "telas_*.md, permissoes.md", "alinhar os papéis da tela com o grupo de permissão")
                        else:
                            s.achado("A02", "baixa", "Papel admitido na tela não lê uma parte opcional do que a visão junta",
                                     f"{rota}: {papel} não lê {tab} ({g}) via {ref}", "telas_*.md",
                                     "aceitável se a tela disser o que cada papel deixa de ver")
        # tela restrita cujo dado o RLS entrega a mais papéis
        if t["modo"] == "lista":
            for ref in t["refs"]:
                g = k.grupo_de.get(ref)
                if g in ("G19", "G08", "G05"):
                    extra = sorted(k.grupos[g]["le"] - t["papeis"])
                    s.verificacoes += 1
                    if extra:
                        s.achado("A04", "media", "Tela esconde de um papel o que a regra do banco deixa esse papel ler",
                                 f"{rota}: {', '.join(extra)} ficam fora da tela, mas leem {ref} ({g})",
                                 "telas_*.md, permissoes.md", "decidir quem está certo e igualar os dois lados")

    # colunas de valor para leitor e assistente
    # o contrato resolve de um de dois jeitos: tabelas de valor separadas, ou regra escrita de que o banco não esconde coluna
    mec = any(k.cita(x) for x in ("processo_item_valor", "O banco não esconde coluna"))
    for tab in TABELAS_COM_VALOR:
        for papel in ("leitor", "assistente"):
            s.verificacoes += 1
            g = k.grupo_de.get(tab)
            if papel in k.grupos[g]["le"] and not mec:
                s.achado("A05", "alta", "O contrato diz que leitor e assistente não recebem preço nem custo, mas não diz como o banco esconde as colunas",
                         f"{papel} lê {tab} inteira pela política do grupo {g}; visão `security_invoker` não esconde coluna",
                         "permissoes.md (G14), dados_00_convencoes.md, dados_11_visoes_e_funcoes.md",
                         "decidir e escrever: ou os valores vão para tabelas próprias, ou o contrato assume que todo papel com acesso ao processo lê os valores")

    # travas de pagamento dependem de dado bancário que o comprador não lê
    s.verificacoes += 1
    if not (k.coluna("fornecedor_exterior", "conta_verificada") or k.coluna("fornecedor_exterior", "tem_conta_verificada")):
        s.achado("A07", "alta", "A agenda de pagamentos mostra a trava 'conta não verificada', mas quem a consulta não pode ler a tabela de contas",
                 "vw_pagamento_agenda precisa de fornecedor_dado_bancario (G08), fechada para comprador e coordenador",
                 "dados_05_sourcing.md, dados_11_visoes_e_funcoes.md",
                 "coluna espelho em fornecedor_exterior, mantida por gatilho, dizendo só se há conta verificada e ativa")
    s.medida("telas com login avaliadas", sum(1 for t in k.telas.values() if t["papeis"] is not None))
    s.medida("papéis", len(PAPEIS))
    return s
