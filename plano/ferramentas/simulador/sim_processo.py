"""S05 — Ciclo de vida do processo no Kanban: milhares de importações do começo ao fim.

Cada cenário sorteia uma importação (modalidade, modal, condição de pagamento, exigências, recompra ou
primeira compra) e uma linha do tempo real (atrasos, reprovação, rolagem, canal, armazenagem), e passa
o processo pelas 14 etapas com as regras do contrato e os itens de verificação do manual. Mede:
- itens obrigatórios que não se aplicam ao processo e precisam ser dispensados à mão;
- dias em que a carga física está à frente do cartão, porque um item obrigatório segura a etapa;
- problemas reais que nenhuma regra de alerta avisa;
- situações sem regra no contrato (pausar, cancelar, embarque parcial, voltar etapa, pagar parceiro);
- volume de alertas por processo.
"""
import random
import statistics
from base import Sim

# Quando cada item obrigatório do manual realmente se aplica. A chave é um trecho do texto do item.
APLICA = [
    ("AFRMM", lambda p: p["mar"]),
    ("Contêiner vazio devolvido", lambda p: p["modal"] == "maritimo_fcl"),
    ("Lacre conferido", lambda p: p["modal"] == "maritimo_fcl"),
    ("Câmbio fechado", lambda p: p["modalidade"] != "encomenda" and p["pct_sinal"] > 0),
    ("Pagamento do sinal", lambda p: p["pct_sinal"] > 0),
    ("Confirmação de recebimento pelo fornecedor", lambda p: p["pct_sinal"] > 0),
    ("Saldo pago contra cópia", lambda p: p["pct_sinal"] < 100 and p["gatilho_saldo"] in ("contra_copia_do_bl", "dias_apos_bl")),
    ("Saldo pago antes do embarque", lambda p: p["pct_sinal"] < 100 and p["gatilho_saldo"] in ("antes_do_embarque", "apos_inspecao")),
    ("Recompra:", lambda p: p["recompra"]),
    ("Bateria:", lambda p: p["bateria"]),
    ("Encomenda:", lambda p: p["modalidade"] == "encomenda"),
    ("Embalagem de madeira", lambda p: p["modal"] != "courier"),
    ("Rascunho da declaração conferido", lambda p: p["modalidade"] == "direta" and p["modal"] != "courier"),
    ("Tributos da remessa expressa", lambda p: p["modal"] == "courier"),
    ("Tributos recolhidos; comprovantes", lambda p: p["modal"] != "courier"),
    ("Canal informado", lambda p: p["modal"] != "courier"),
    ("ICMS recolhido", lambda p: p["modal"] != "courier"),
    ("Desembaraço registrado", lambda p: p["modal"] != "courier"),
    ("Documentos enviados ao despachante", lambda p: p["modal"] != "courier"),
    ("Inspeção pré-embarque realizada", lambda p: p["inspecao"]),
    ("Relatório recebido e decisão", lambda p: p["inspecao"]),
    ("Reprovação tratada", lambda p: p["inspecao"] and p["reprovou"]),
    ("Licença deferida", lambda p: p["licenca"]),
    ("pelo menos três fornecedores", lambda p: not p["recompra"]),
    ("Amostra aprovada e guardada", lambda p: not p["recompra"]),
    ("Diligência do fornecedor", lambda p: not p["recompra"]),
    ("Classe do fornecedor registrada", lambda p: not p["recompra"]),
    ("BL original recebido", lambda p: p["mar"]),
    ("BL emitido", lambda p: p["modal"] != "courier"),
    ("Rascunho do BL", lambda p: p["mar"]),
    ("Rascunhos de invoice", lambda p: True),
    ("Reserva confirmada, com navio", lambda p: p["modal"] != "courier"),
    ("Seguro internacional contratado", lambda p: p["modal"] != "courier"),
    ("Numerário estimado", lambda p: p["modal"] != "courier"),
    ("Declaração registrada (DUIMP)", lambda p: p["modal"] != "courier"),
    ("Presença de carga", lambda p: p["modal"] != "courier"),
    ("Atracação e descarga", lambda p: p["modal"] != "courier"),
    ("Armazenagem e taxas do terminal", lambda p: p["modal"] != "courier"),
    ("Carga liberada pelo armador", lambda p: p["mar"]),
    ("Transporte contratado", lambda p: p["modal"] != "courier"),
    ("Prestação de contas do despachante", lambda p: p["modal"] != "courier"),
    ("Amostra de pré-produção", lambda p: not p["recompra"] or p["personalizado"]),
]

# Nome das condições que o manual pode marcar no item, entre chaves, e como se avaliam.
CONDICOES = {
    "maritimo": lambda p: p["mar"],
    "conteiner_cheio": lambda p: p["modal"] == "maritimo_fcl",
    "nao_courier": lambda p: p["modal"] != "courier",
    "tem_sinal": lambda p: p["pct_sinal"] > 0,
    "tem_saldo": lambda p: p["pct_sinal"] < 100,
    "cambio_da_empresa": lambda p: p["modalidade"] != "encomenda",
    "tem_sinal_com_cambio": lambda p: p["modalidade"] != "encomenda" and p["pct_sinal"] > 0,
    "exige_inspecao": lambda p: p["inspecao"],
    "inspecao_reprovada": lambda p: p["inspecao"] and p["reprovou"],
    "exige_licenca_antes_do_embarque": lambda p: p["licenca"],
    "primeira_compra": lambda p: not p["recompra"],
    "primeira_compra_ou_personalizado": lambda p: not p["recompra"] or p["personalizado"],
    "recompra": lambda p: p["recompra"],
    "saldo_contra_bl": lambda p: p["pct_sinal"] < 100 and p["gatilho_saldo"] in ("contra_copia_do_bl", "dias_apos_bl"),
    "saldo_antes_do_embarque": lambda p: p["pct_sinal"] < 100 and p["gatilho_saldo"] in ("antes_do_embarque", "apos_inspecao"),
    "courier": lambda p: p["modal"] == "courier",
    "declaracao_propria": lambda p: p["modalidade"] == "direta",
    "encomenda": lambda p: p["modalidade"] == "encomenda",
    "tem_bateria": lambda p: p["bateria"],
}


def aplica_de_verdade(texto, p):
    for trecho, f in APLICA:
        if trecho.lower() in texto.lower():
            return f(p)
    return True


def sortear(rnd):
    modalidade = rnd.choices(["direta", "conta_e_ordem", "encomenda"], [60, 20, 20])[0]
    modal = rnd.choices(["maritimo_fcl", "maritimo_lcl", "aereo", "courier"], [55, 22, 18, 5])[0]
    p = dict(modalidade=modalidade, modal=modal, mar=modal.startswith("maritimo"),
             pct_sinal=rnd.choices([0, 30, 50, 100], [8, 62, 15, 15])[0],
             gatilho_saldo=rnd.choices(["contra_copia_do_bl", "antes_do_embarque", "dias_apos_bl", "apos_inspecao"], [55, 30, 8, 7])[0],
             inspecao=rnd.random() < 0.85, licenca=rnd.random() < 0.15, recompra=rnd.random() < 0.45,
             personalizado=rnd.random() < 0.7, parcial=rnd.random() < 0.10, cancela=rnd.random() < 0.03,
             pausa=rnd.random() < 0.04, volta=rnd.random() < 0.06, valor_usd=rnd.choice([4000, 9000, 15000, 28000, 45000, 80000]))
    p["reprovou"] = p["inspecao"] and rnd.random() < 0.10
    p["bateria"] = rnd.random() < 0.06
    # linha do tempo real
    p["prod_prazo"] = rnd.choice([25, 30, 35, 45, 60])
    p["prod_atraso"] = int(rnd.uniform(3, 25)) if rnd.random() < 0.30 else 0
    p["fornecedor_avisa"] = rnd.random() < 0.60
    p["pega_ano_novo"] = rnd.random() < 0.14
    p["rolou"] = p["mar"] and rnd.random() < 0.12
    p["rastreio_antes_da_partida"] = rnd.random() < 0.5
    p["transito"] = rnd.choice([35, 40, 45, 50, 55]) if p["mar"] else rnd.randint(4, 9)
    p["eta_passos"] = [rnd.choice([1, 1, 1, 2]) for _ in range(rnd.choice([0, 0, 1, 3, 5, 8]))] if p["mar"] else []
    p["canal"] = rnd.choices(["verde", "amarelo", "vermelho", "cinza"], [85, 8, 6, 1])[0]
    p["dias_despacho"] = {"verde": rnd.randint(1, 3), "amarelo": rnd.randint(4, 8), "vermelho": rnd.randint(7, 20), "cinza": rnd.randint(30, 90)}[p["canal"]]
    p["dias_no_terminal"] = rnd.randint(1, 4) + p["dias_despacho"] + rnd.randint(1, 5)
    p["periodo_armazenagem"] = rnd.choice([7, 10])
    p["free_time"] = rnd.choice([7, 10, 14, 21])
    p["dias_ate_devolver"] = p["dias_no_terminal"] + rnd.randint(1, 4)
    # dias em relação à chegada (positivo = depois de a carga chegar)
    p["original_atraso"] = rnd.randint(1, 6) if rnd.random() < 0.12 else rnd.randint(-15, -1)
    p["numerario_atraso"] = rnd.randint(1, 4) if rnd.random() < 0.15 else rnd.randint(-10, -1)
    p["saldo_atraso"] = rnd.randint(1, 5) if rnd.random() < 0.10 else rnd.randint(-12, -1)
    p["sem_seguro_no_embarque"] = rnd.random() < 0.07
    p["licenca_atrasada"] = p["licenca"] and rnd.random() < 0.15
    p["cambio_subiu"] = rnd.random() < 0.15
    p["cotacao_venceu"] = (not p["recompra"]) and rnd.random() < 0.20
    p["falta_no_recebimento"] = rnd.random() < 0.08
    p["catalogo_atrasado"] = modalidade == "direta" and rnd.random() < 0.10
    p["paga_parceiro_exterior"] = p["inspecao"] and rnd.random() < 0.5   # inspetora paga por remessa
    return p


def rodar(manual, spec, n=10000, semente=7):
    s = Sim("S05", "Ciclo de vida do processo no Kanban",
            [f"{n} importações sorteadas. Modalidade: 60% direta, 20% conta e ordem, 20% encomenda. Modal: 55% contêiner cheio, 22% carga fracionada, 18% aéreo, 5% courier.",
             "Sinal de 0%, 30%, 50% ou 100%; 85% com inspeção; 15% com licença; 45% recompra de fornecedor já homologado.",
             "Linha do tempo: 30% com atraso de produção (40% deles sem aviso do fornecedor), 12% com rolagem, canal verde em 85%; "
             "original do conhecimento atrasado em 12%, numerário em 15% e saldo em 10% dos processos.",
             "As frequências são premissas do gerador, não estatística do setor; servem para achar as situações, não para medir o mercado."])
    rnd = random.Random(semente)
    disp_por_proc, lag_dias, alertas_por_proc = [], [], []
    com_dispensa = com_lag = 0
    prob = dict(ocorridos=0, avisados=0)
    sem_aviso = {}
    ev = dict(pausa=0, cancela=0, parcial=0, volta=0, parceiro=0)
    marcados = sum(1 for e in manual.etapas for i in e["itens"] if i["marcas"])

    def problema(nome, alerta, cond=True):
        prob["ocorridos"] += 1
        if cond and alerta in manual.alertas:
            prob["avisados"] += 1
        else:
            sem_aviso[nome] = sem_aviso.get(nome, 0) + 1

    for _ in range(n):
        s.cenarios += 1
        p = sortear(rnd)
        # 1. itens obrigatórios que não se aplicam
        dispensas = 0
        for e in manual.etapas:
            if p["modal"] in e.get("fora_dos_modais", []):
                continue  # etapa que não se aplica ao modal: o cartão pula
            for i in e["itens"]:
                if not i["obrigatorio"]:
                    continue
                s.verificacoes += 1
                if i["marcas"]:
                    for mc in i["marcas"]:
                        if mc.strip() not in CONDICOES:
                            s.achado("K00", "media", "Condição marcada no manual que a simulação não conhece", mc)
                    instanciado = all(CONDICOES.get(m.strip(), lambda _p: True)(p) for m in i["marcas"])
                else:
                    instanciado = True
                if instanciado and not aplica_de_verdade(i["texto"], p):
                    dispensas += 1
        disp_por_proc.append(dispensas)
        com_dispensa += dispensas > 0

        # 2. carga à frente do cartão (etapa 'transito' só fecha com original, saldo e numerário)
        if p["modal"] != "courier":
            atraso = max(p["original_atraso"] if p["mar"] else -99, p["numerario_atraso"],
                         p["saldo_atraso"] if p["pct_sinal"] < 100 and p["gatilho_saldo"] in ("contra_copia_do_bl", "dias_apos_bl") else -99)
            s.verificacoes += 1
            if atraso > 0 and not spec["avanco_por_evento"]:
                com_lag += 1
                lag_dias.append(atraso)

        # 3. problemas reais contra as regras de alerta
        n_alertas = 2  # antidumping/planejamento e afins: base mínima por processo
        if p["prod_atraso"]:
            if p["fornecedor_avisa"]:
                problema("atraso de produção avisado", "PRODUCAO_ATRASADA")
            else:
                problema("atraso de produção sem aviso do fornecedor", "CARGA_PRONTA_VENCIDA")
            n_alertas += 1
        if p["pega_ano_novo"]:
            problema("produção sobre o Ano Novo Chinês", "FERIADO_CHINA")
            n_alertas += 1
        if p["rolou"]:
            problema("carga rolada", "CARGA_ROLADA", p["rastreio_antes_da_partida"] or spec["rolagem_manual"])
            n_alertas += 1
        if sum(p["eta_passos"]) >= 5:
            # deriva lenta: cada passo é menor que a tolerância de 2 dias
            base_anterior = all(x < 2 for x in p["eta_passos"])
            problema("previsão de chegada escorregou 5 dias ou mais em passos pequenos", "ETA_MUDOU",
                     spec["eta_base_definida"] or not base_anterior)
            n_alertas += len(p["eta_passos"]) // 2
        if p["dias_no_terminal"] > p["periodo_armazenagem"] and p["modal"] != "courier":
            problema("armazenagem virou de período no terminal", "ARMAZENAGEM_MUDA_DE_PERIODO")
        if p["modal"] == "maritimo_fcl":
            if p["dias_ate_devolver"] > p["free_time"]:
                problema("contêiner além do free time", "FREE_TIME_VENCIDO")
                n_alertas += 3 + (p["dias_ate_devolver"] - p["free_time"])  # 7, 3 e 1 dia antes, e um por dia vencido
            elif p["dias_ate_devolver"] > p["free_time"] - 7:
                n_alertas += 1
        if p["licenca_atrasada"]:
            problema("licença ainda não deferida perto do embarque", "LICENCA_PENDENTE")
        if p["sem_seguro_no_embarque"] and p["modal"] != "courier":
            problema("embarcou sem seguro contratado", "EMBARCOU_COM_PENDENCIA")
        if p["cambio_subiu"] and p["modalidade"] != "encomenda" and p["pct_sinal"] < 100:
            problema("câmbio subiu mais de 5% entre o pedido e o saldo", "CAMBIO_ACIMA_DO_ORCADO")
        if p["cotacao_venceu"]:
            problema("cotação do fornecedor venceu antes do pedido", "COTACAO_VENCENDO")
        if p["falta_no_recebimento"]:
            problema("falta ou avaria com prazo de reclamação correndo", "PRAZO_DE_RECLAMACAO_VENCENDO")
        if p["catalogo_atrasado"]:
            problema("produto ainda não ativo no Catálogo perto da chegada", "CATALOGO_PENDENTE")
        if p["original_atraso"] > -7 and p["mar"]:
            problema("original do conhecimento não chegou perto da chegada", "ORIGINAL_NAO_RECEBIDO")
            n_alertas += 1
        if p["numerario_atraso"] > -5 and p["modal"] != "courier":
            problema("numerário não aprovado perto da chegada", "NUMERARIO_NAO_APROVADO")
            n_alertas += 1
        if p["canal"] != "verde":
            problema("declaração em canal amarelo, vermelho ou cinza", "CANAL_NAO_VERDE")
            n_alertas += 1
        if p["dias_despacho"] >= 11:
            problema("declaração parada em conferência por 11 dias ou mais", "DECLARACAO_SEM_DESEMBARACO")
            n_alertas += 1
        n_alertas += 2  # pagamentos vencendo
        alertas_por_proc.append(n_alertas)

        # 4. situações sem regra
        if p["pausa"]:
            ev["pausa"] += 1
            s.verificacoes += 1
            if not spec["f_pausar"]:
                s.achado("K05", "alta", "Pausar e retomar um processo não têm regra: prazos, alertas e semáforo continuam correndo",
                         "processo pausado à espera de decisão do cliente", "dados_11", "funções pausar_processo e retomar_processo")
        if p["cancela"]:
            ev["cancela"] += 1
            s.verificacoes += 1
            if not spec["f_cancelar"]:
                s.achado("K06", "alta", "Cancelar um processo não tem regra: a quantidade continua alocada no pedido, o valor continua previsto no Radar e os pagamentos previstos ficam na agenda",
                         f"cancelamento com sinal de {p['pct_sinal']}% e valor de US$ {p['valor_usd']}", "dados_11", "função cancelar_processo")
        if p["parcial"]:
            ev["parcial"] += 1
            s.verificacoes += 1
            if not spec["etapa_inicial"]:
                s.achado("K07", "alta", "Segundo embarque de um pedido já em produção nasce na etapa de planejamento, com os itens de cotação e sinal de novo",
                         "embarque parcial 2 de um pedido com sinal já pago", "dados_11 (criar_processo)",
                         "criar_processo aceita etapa inicial e herda do pedido o que já foi feito")
            if not spec["saldo_por_embarque"]:
                s.achado("K08", "alta", "Embarque parcial: não há regra para dividir o sinal pago e calcular o saldo de cada embarque",
                         f"pedido com sinal de {p['pct_sinal']}% saindo em dois embarques", "dados_09, dados_11",
                         "saldo do embarque = valor da invoice do embarque menos a parte do sinal proporcional ao valor embarcado")
        if p["volta"]:
            ev["volta"] += 1
            s.verificacoes += 1
            if not spec["checklist_idempotente"]:
                s.achado("K09", "media", "Voltar uma etapa e avançar de novo: o contrato não diz se a lista de verificação é copiada outra vez nem o que acontece com o marco já gravado",
                         "reinspeção: o cartão volta de 'embarque' para 'inspeção' e avança de novo", "dados_11 (mover_processo_etapa, instanciar_checklist_etapa)",
                         "ao reentrar, reabrir só os itens marcados e nunca duplicar; o marco de saída guarda a última data")
        if p["paga_parceiro_exterior"] or p["modalidade"] == "encomenda":
            ev["parceiro"] += 1
            s.verificacoes += 1
            if not spec["conta_de_parceiro"]:
                s.achado("K10", "alta", "Pagamento a parceiro (trading na encomenda, inspetora no exterior) esbarra na trava de conta verificada: só fornecedor tem cadastro de conta",
                         f"modalidade {p['modalidade']}" + (", inspeção paga por remessa" if p["paga_parceiro_exterior"] else ""),
                         "dados_05 (fornecedor_dado_bancario), dados_11 (liberar_pagamento)",
                         "conta bancária também para parceiro; pagamento em reais a parceiro nacional segue pelo Finance, sem a trava")

    med = statistics.mean(disp_por_proc)
    if com_dispensa:
        s.achado("K01", "alta", "Itens obrigatórios que não se aplicam ao processo travam a etapa e precisam ser dispensados à mão, um por um",
                 f"{100*com_dispensa/n:.0f}% dos processos; média de {med:.1f} dispensas por processo; máximo {max(disp_por_proc)}",
                 "dados_06 (kanban_etapa_item_modelo), 05_MANUAL §2",
                 "condição por item (tem sinal, exige inspeção, modal, primeira compra...) avaliada ao copiar a lista para o processo")
        s.achados["K01"]["ocorrencias"] = com_dispensa
    if com_lag:
        s.achado("K02", "alta", "A carga chega e o cartão fica preso em 'em trânsito', porque um item obrigatório ainda está pendente",
                 f"{100*com_lag/n:.0f}% dos processos; cartão atrasado em média {statistics.mean(lag_dias):.1f} dias em relação à carga",
                 "dados_11 (mover_processo_etapa, registrar_evento_rastreio)",
                 "evento físico move o cartão e leva a pendência junto: ela continua visível e trava a saída seguinte")
        s.achados["K02"]["ocorrencias"] = com_lag
    for nome, q in sorted(sem_aviso.items(), key=lambda x: -x[1]):
        a = s.achado("K03", "alta", "Problema real que nenhuma regra de alerta avisa", f"{nome}: {q} casos", "05_MANUAL §5, dados_10", "criar a regra de alerta")
        a["ocorrencias"] += q - 1
    s.medida("processos que precisam de dispensa manual", f"{100*com_dispensa/n:.0f}%")
    s.medida("dispensas manuais por processo (média)", round(med, 2))
    s.medida("itens do manual com condição marcada", marcados)
    s.medida("processos com a carga à frente do cartão", f"{100*com_lag/n:.0f}%")
    s.medida("problemas reais ocorridos", prob["ocorridos"])
    s.medida("problemas reais avisados por alguma regra", f"{100*prob['avisados']/max(1,prob['ocorridos']):.0f}%")
    s.medida("alertas por processo (média e máximo)", f"{statistics.mean(alertas_por_proc):.1f} e {max(alertas_por_proc)}")
    s.medida("pausas, cancelamentos, embarques parciais, voltas de etapa", f"{ev['pausa']}, {ev['cancela']}, {ev['parcial']}, {ev['volta']}")
    s.medida("processos com pagamento a parceiro", ev["parceiro"])
    return s
