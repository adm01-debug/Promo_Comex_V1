"""S11 — Eventos entre sistemas: o que o outro lado fica sabendo.

Cada cenário é a vida de um processo contada em fatos (mudança de etapa com idas e voltas, previsão de
chegada que muda e às vezes volta para uma data já avisada, pagamento liberado, travado por troca de
conta e liberado de novo, cancelamento). Os fatos viram eventos com a chave de negócio escrita na
tabela de eventos de plano/contrato/integracoes.md; a entrega repete e chega fora de ordem; quem recebe
descarta chave repetida, como faz o kit. No fim, compara o que o destino ficou sabendo com a verdade.
"""
import random
import re
from base import Sim
from contrato import CONTRATO, ler


def chaves_dos_eventos():
    txt = ler(CONTRATO / "integracoes.md")
    out = {}
    for ln in txt.splitlines():
        m = re.match(r"^\| `([a-z_]+\.[a-z_]+)` \| ([^|]+)\| `([^`]+)` \|", ln)
        if m:
            out[m.group(1)] = m.group(3)
    return out


def montar(chave, campos):
    return re.sub(r"\{([a-z_]+)\}", lambda m: str(campos.get(m.group(1), "{" + m.group(1) + "}")), chave)


def rodar(n=6000, semente=67):
    s = Sim("S11", "Eventos entre sistemas",
            [f"{n} processos. Cada um: de 3 a 14 mudanças de etapa (8% voltam etapa), de 0 a 6 mudanças de previsão de chegada (25% voltam para uma data já avisada), "
             "um pagamento liberado (5% travados por troca de conta e liberados de novo), 3% cancelados.",
             "Entrega: cada evento chega de uma a três vezes e 20% fora de ordem; o destino descarta chave de negócio repetida."])
    rnd = random.Random(semente)
    ch = chaves_dos_eventos()
    s.medida("tipos de evento com chave lidos do contrato", len(ch))
    eta_errado = etapa_perdida = pag_errado = cancel_sem_evento = 0
    for pid in range(n):
        s.cenarios += 1
        eventos = []   # (tipo, chave, carga)
        # etapas
        etapa, seq = 1, 0
        entradas_reais = []
        for _ in range(rnd.randint(3, 14)):
            etapa = max(1, etapa - 1) if rnd.random() < 0.08 else min(14, etapa + 1)
            seq += 1
            entradas_reais.append((etapa, seq))
            eventos.append(("importacao.etapa_alterada", montar(ch.get("importacao.etapa_alterada", "?"),
                            dict(comex_processo_id=pid, codigo=etapa, sequencia=seq)), ("etapa", etapa, seq)))
        # previsão de chegada
        datas, eta, k_eta = [], 100, 0
        for _ in range(rnd.choice([0, 0, 1, 2, 3, 4, 6])):
            if datas and rnd.random() < 0.25:
                eta = rnd.choice(datas)
            else:
                eta = eta + rnd.choice([-3, -2, 2, 3, 5])
            datas.append(eta)
            k_eta += 1
            eventos.append(("importacao.chegada_prevista", montar(ch.get("importacao.chegada_prevista", "?"),
                            dict(comex_processo_id=pid, data=eta, sequencia=k_eta)), ("eta", eta, k_eta)))
        # pagamento
        lib = 1
        eventos.append(("pagamento_exterior.solicitado", montar(ch.get("pagamento_exterior.solicitado", "?"),
                        dict(comex_pagamento_id=pid, sequencia=lib)), ("pag", "solicitado", lib)))
        travou = rnd.random() < 0.05
        if travou:
            if "pagamento_exterior.suspenso" in ch:
                eventos.append(("pagamento_exterior.suspenso", montar(ch["pagamento_exterior.suspenso"],
                                dict(comex_pagamento_id=pid, sequencia=lib)), ("pag", "suspenso", lib)))
            lib += 1
            eventos.append(("pagamento_exterior.solicitado", montar(ch.get("pagamento_exterior.solicitado", "?"),
                            dict(comex_pagamento_id=pid, sequencia=lib)), ("pag", "solicitado", lib)))
        cancelou = rnd.random() < 0.03
        if cancelou and "importacao.cancelada" in ch:
            eventos.append(("importacao.cancelada", montar(ch["importacao.cancelada"], dict(comex_processo_id=pid)), ("cancel",)))
        # entrega: repetição e fora de ordem; o destino guarda o mais novo pela sequência do fato
        fila = []
        for e in eventos:
            fila += [e] * rnd.randint(1, 3)
        for i in range(len(fila) - 1):
            if rnd.random() < 0.20:
                fila[i], fila[i + 1] = fila[i + 1], fila[i]
        vistas = set()
        dest_eta = (None, 0)
        dest_etapas = set()
        dest_pag = {}
        dest_cancel = False
        for tipo, chave, carga in fila:
            s.verificacoes += 1
            if chave in vistas:
                continue
            vistas.add(chave)
            if carga[0] == "eta" and carga[2] > dest_eta[1]:
                dest_eta = (carga[1], carga[2])
            elif carga[0] == "etapa":
                dest_etapas.add((carga[1], carga[2]))
            elif carga[0] == "pag":
                dest_pag[(carga[1], carga[2])] = True
            elif carga[0] == "cancel":
                dest_cancel = True
        if datas and dest_eta[0] != datas[-1]:
            eta_errado += 1
        if len(dest_etapas) != len(entradas_reais):
            etapa_perdida += 1
        if travou and (("solicitado", 2) not in dest_pag or ("suspenso", 1) not in dest_pag):
            pag_errado += 1
        if cancelou and not dest_cancel:
            cancel_sem_evento += 1
    if eta_errado:
        s.achado("V01", "alta", "A previsão de chegada volta para uma data já avisada e o evento é descartado como repetido: o destino fica com a data errada",
                 f"{eta_errado} de {n} processos terminam com o Estoki esperando a carga em outra data", "integracoes.md §5.3 (importacao.chegada_prevista)",
                 "chave de negócio com a sequência do aviso, não só com a data")
        s.achados["V01"]["ocorrencias"] = eta_errado
    if etapa_perdida:
        s.achado("V02", "alta", "Entrada repetida na mesma etapa (depois de voltar) é descartada: a tarefa da etapa não nasce de novo",
                 f"{etapa_perdida} de {n} processos", "integracoes.md §5.3 (importacao.etapa_alterada)", "chave com a sequência da mudança")
        s.achados["V02"]["ocorrencias"] = etapa_perdida
    if pag_errado:
        s.achado("V03", "bloqueio", "Pagamento liberado, travado por troca de conta e liberado de novo: o Finance não fica sabendo da trava nem da segunda liberação e paga pela primeira",
                 f"{pag_errado} de {n} processos (todos os que tiveram a conta trocada depois da liberação)", "integracoes.md §5.3 (pagamento_exterior.solicitado)",
                 "evento novo `pagamento_exterior.suspenso` e chave do pedido de pagamento com o número da liberação")
        s.achados["V03"]["ocorrencias"] = pag_errado
    if cancel_sem_evento:
        s.achado("V04", "alta", "Processo cancelado sem evento: o Estoki continua com a previsão de recebimento e as tarefas continuam abertas",
                 f"{cancel_sem_evento} de {n} processos cancelados", "integracoes.md §5.3, dados_11 (cancelar_processo)", "evento novo `importacao.cancelada`")
        s.achados["V04"]["ocorrencias"] = cancel_sem_evento
    return s
