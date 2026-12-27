"""S06 — Rastreio, datas e free time: fluxos de eventos do dia a dia.

Cada cenário é um embarque com eventos vindos de uma ou duas fontes: repetidos, corrigidos,
e fora de ordem. Confere a gravação idempotente, a data que vale para cada marco, o alerta de
mudança de previsão e a conta do free time. Onde o
contrato admite duas leituras, roda as duas e conta em quantos embarques o resultado diverge.
"""
import hashlib
import random
from base import Sim

MARCOS = ["embarcado", "chegada_destino", "atracado", "descarregado", "presenca_de_carga"]


def h(*p):
    return hashlib.sha256("|".join(str(x) for x in p).encode()).hexdigest()


def rodar(spec, n=6000, semente=11):
    s = Sim("S06", "Rastreio, datas e free time",
            [f"{n} embarques marítimos. 35% rastreados por duas fontes. Em 25% a fonte corrige o horário de um evento já enviado; "
             "em 30% reenvia o mesmo evento.",
             "Previsão de chegada: de 0 a 8 mudanças por embarque, de 1 ou 2 dias cada."])
    rnd = random.Random(semente)
    dup_marco = div_politica = 0
    eta_miss_ant = eta_miss_orig = eta_alertas_ant = eta_alertas_orig = eta_alertas_ult = eta_casos = 0
    ft_div = 0
    ft_custo = 0.0
    cruzou = 0
    for _ in range(n):
        s.cenarios += 1
        duas = rnd.random() < 0.35
        gravados = {}      # hash -> evento
        por_codigo = {}    # codigo -> lista de (ocorrido, recebido_seq, fonte)
        seq = 0
        base = {"embarcado": 0, "chegada_destino": 99, "atracado": 100, "descarregado": 101, "presenca_de_carga": 102}
        fluxo = []
        for fonte in (["A", "B"] if duas else ["A"]):
            for cod in MARCOS:
                t = base[cod] * 24 + (rnd.choice([0, 0, 0, 1, 2, 5]) if fonte == "B" else 0)   # horas; a 2ª fonte costuma diferir
                fluxo.append((fonte, cod, t))
                if rnd.random() < 0.30:
                    fluxo.append((fonte, cod, t))                      # reenvio idêntico
                if rnd.random() < 0.25 and cod in ("atracado", "descarregado"):
                    fluxo.append((fonte, cod, t + rnd.choice([3, 6, 24])))  # correção de horário
        rnd.shuffle(fluxo)
        for fonte, cod, t in fluxo:
            seq += 1
            chave = h("emb", "cont", cod, t, "BRSSZ")
            s.verificacoes += 1
            if chave in gravados:
                continue
            gravados[chave] = (fonte, cod, t)
            por_codigo.setdefault(cod, []).append((t, seq, fonte))
        # 1. o mesmo marco com mais de um horário
        multi = [c for c, v in por_codigo.items() if len(v) > 1]
        if multi:
            dup_marco += 1
            ult_recebido = {c: max(v, key=lambda x: x[1])[0] for c, v in por_codigo.items()}
            mais_tarde = {c: max(v)[0] for c, v in por_codigo.items()}
            primeiro = {c: min(v, key=lambda x: x[1])[0] for c, v in por_codigo.items()}
            s.verificacoes += 1
            if any(len({ult_recebido[c] // 24, mais_tarde[c] // 24, primeiro[c] // 24}) > 1 for c in multi):
                div_politica += 1   # a diferença muda o dia, não só a hora
        # 3. alerta de mudança de previsão: três leituras da base de comparação
        passos = [rnd.choice([1, 1, 1, 2]) * rnd.choice([1, 1, 1, -1]) for _ in range(rnd.choice([0, 0, 1, 3, 5, 8]))]
        if passos:
            eta_casos += 1
            tol = 2
            eta0 = eta = 100
            ult_avisada = 100
            al_ant = al_orig = al_ult = 0
            orig_avisou = False
            for d in passos:
                novo = eta + d
                if abs(novo - eta) >= tol:
                    al_ant += 1
                if abs(novo - eta0) >= tol and not orig_avisou:
                    al_orig += 1
                    orig_avisou = True
                if abs(novo - ult_avisada) >= tol:
                    al_ult += 1
                    ult_avisada = novo
                eta = novo
            desvio = abs(eta - eta0)
            s.verificacoes += 3
            eta_alertas_ant += al_ant
            eta_alertas_orig += al_orig
            eta_alertas_ult += al_ult
            if desvio >= 5 and al_ant == 0:
                eta_miss_ant += 1
            if desvio >= 5 and al_orig == 1 and abs(eta - eta0) - tol >= 4:
                eta_miss_orig += 1    # avisou uma vez com 2 dias e nunca mais, embora o desvio tenha crescido 4 dias ou mais
        # 4. free time: o dia da descarga conta ou não
        ft = rnd.choice([7, 10, 14, 21])
        devolucao = 101 + rnd.randint(3, 26)
        fim_incl = 101 + ft - 1
        fim_excl = 101 + ft
        s.verificacoes += 1
        exc_incl = max(0, devolucao - fim_incl)
        exc_excl = max(0, devolucao - fim_excl)
        if exc_incl != exc_excl:
            ft_div += 1
            ft_custo += (exc_incl - exc_excl) * rnd.choice([90, 120, 180])
        if duas:
            cruzou += 1
    s.medida("embarques com o mesmo marco gravado em mais de um horário", f"{100*dup_marco/n:.0f}%")
    s.medida("embarques em que o dia do marco muda conforme a leitura da regra", f"{100*div_politica/n:.0f}%")
    if div_politica and not spec["marco_qual_evento_vale"]:
        s.achado("R01", "alta", "Quando o mesmo marco chega com horários diferentes (correção da fonte ou segunda fonte), o contrato não diz qual vale",
                 f"{div_politica} de {n} embarques: o dia de atracação ou de descarga muda conforme se use o último recebido, o mais tarde ou o primeiro",
                 "dados_11 (registrar_evento_rastreio, registrar_marco), dados_07 (rastreio_evento)",
                 "vale o evento real mais recente recebido da fonte de maior prioridade; os demais ficam na linha do tempo")
        s.achados["R01"]["ocorrencias"] = div_politica
    if eta_casos and not spec["eta_base_definida"]:
        s.achado("R02", "alta", "Alerta de mudança de previsão de chegada: o contrato não diz contra o que comparar",
                 f"em {eta_casos} embarques com mudança: comparando com a previsão anterior, {eta_miss_ant} embarques escorregaram 5 dias ou mais sem nenhum aviso; "
                 f"comparando com a primeira previsão, {eta_miss_orig} avisaram uma vez e ficaram calados enquanto o atraso crescia; "
                 f"comparando com a última previsão avisada, {eta_alertas_ult} avisos no total, sem silêncio",
                 "05_MANUAL §5 (ETA_MUDOU), dados_07 (embarque)", "comparar com a última previsão avisada, guardada em coluna própria")
        s.achados["R02"]["ocorrencias"] = eta_miss_ant + eta_miss_orig
    if ft_div and not spec["free_time_dia_base"]:
        s.achado("R03", "alta", "Free time: o contrato não diz se o dia da descarga conta como primeiro dia",
                 f"{ft_div} de {n} contêineres devolvidos depois do prazo têm um dia de diferença na cobrança; em média US$ {ft_custo/ft_div:.0f} por contêiner",
                 "dados_07 (embarque.free_time_fim, conteiner)", "campo dizendo se o dia base conta; padrão: conta, que é a leitura mais cara, e o usuário ajusta pelo contrato do armador")
        s.achados["R03"]["ocorrencias"] = ft_div
    # 5. data local do fato: evento chega com instante em UTC; a data de descarga é a do porto (UTC−3)
    virou = 0
    for _ in range(n):
        s.verificacoes += 1
        hora_utc = rnd.uniform(0, 24)
        if hora_utc < 3:          # ainda é o dia anterior em Santos
            virou += 1
    if virou and not spec["data_local_do_fato"]:
        s.achado("R04", "alta", "O contrato não diz em que fuso se tira a data de um evento: tirando do instante em UTC, a descarga cai no dia seguinte e o free time conta errado",
                 f"{virou} de {n} descargas ({100*virou/n:.1f}%) acontecem entre 21h e meia-noite no porto, quando em UTC já é o dia seguinte",
                 "dados_00_convencoes.md, dados_07 (embarque, conteiner)", "regra única: campo `date` guarda a data local do lugar do fato; hora fica em `timestamptz`; tela em horário de Brasília")
        s.achados["R04"]["ocorrencias"] = virou
    s.medida("descargas em que a data em UTC difere da data no porto", f"{100*virou/n:.1f}%")
    s.medida("embarques com mudança de previsão", eta_casos)
    s.medida("contêineres com um dia de diferença no free time conforme a leitura", ft_div)
    return s
