"""S10 — Prazos: da data em que a mercadoria precisa estar no estoque até a data limite do pedido.

Cada cenário é uma data de necessidade em 2027 e uma rota. Calcula a data limite do pedido de trás para
frente, com e sem a parada de fábrica do Ano Novo Chinês (06/02/2027) e da Golden Week, e mede o erro de
quem planeja sem a parada. Também confere se o processo tem onde guardar essas duas datas.
"""
import datetime as dt
import random
from base import Sim

PARADAS = [(dt.date(2027, 1, 25), dt.date(2027, 2, 21)), (dt.date(2027, 10, 1), dt.date(2027, 10, 7)),
           (dt.date(2028, 1, 14), dt.date(2028, 2, 10))]


def recuar_producao(fim, dias):
    """Volta `dias` de produção a partir de `fim`, sem contar os dias de fábrica parada."""
    d = fim
    while dias > 0:
        d -= dt.timedelta(days=1)
        if not any(a <= d <= b for a, b in PARADAS):
            dias -= 1
    return d


def rodar(k, spec, n=5000, semente=53):
    s = Sim("S10", "Prazos: da necessidade no estoque à data limite do pedido",
            [f"{n} datas de necessidade entre março de 2027 e fevereiro de 2028; produção de 25 a 60 dias; trânsito de 35 a 55 dias (marítimo) ou 5 a 9 (aéreo).",
             "Parada de fábrica considerada: de 25/01 a 21/02/2027 (Ano Novo Chinês em 06/02/2027) e de 01 a 07/10/2027."])
    rnd = random.Random(semente)
    erro, erro_dias, tarde = 0, [], 0
    for _ in range(n):
        s.cenarios += 1
        need = dt.date(2027, 3, 1) + dt.timedelta(days=rnd.randint(0, 364))
        prod = rnd.choice([25, 30, 35, 45, 60])
        aereo = rnd.random() < 0.2
        transito = rnd.randint(5, 9) if aereo else rnd.choice([35, 40, 45, 50, 55])
        depois = 3 + 5 + 3 + 3 + 2          # chegada, despacho, liberação, transporte, recebimento
        antes = 5 + 10 + 5 + 3              # inspeção, embarque, pedido, sinal
        carga_pronta = need - dt.timedelta(days=depois + transito + 10 + 5)
        ini_sem = carga_pronta - dt.timedelta(days=prod)
        ini_com = recuar_producao(carga_pronta, prod)
        limite_sem = ini_sem - dt.timedelta(days=8)
        limite_com = ini_com - dt.timedelta(days=8)
        s.verificacoes += 2
        if limite_com != limite_sem:
            erro += 1
            erro_dias.append((limite_sem - limite_com).days)
        if limite_com < dt.date(2026, 12, 27):
            tarde += 1
    s.medida("cenários em que a parada de fábrica muda a data limite do pedido", f"{100*erro/n:.0f}%")
    if erro_dias:
        s.medida("dias de erro de quem planeja sem a parada (média e máximo)", f"{sum(erro_dias)/len(erro_dias):.0f} e {max(erro_dias)}")
    s.medida("necessidades de 2027 cuja data limite do pedido já passou em 27/12/2026", f"{100*tarde/n:.0f}%")
    s.verificacoes += 2
    if not (k.coluna("processo_importacao", "data_necessidade") and k.coluna("processo_importacao", "data_limite_pedido")):
        s.achado("Z01", "alta", "O processo não tem onde guardar a data de necessidade nem a data limite do pedido: o item da etapa de planejamento e o alerta DATA_LIMITE_PEDIDO ficam sem dado",
                 "as duas datas só existem em `plano_importacao`, que é o plano de compras do mês", "dados_06 (processo_importacao)",
                 "duas colunas no processo, preenchidas pelo planejador de prazos")
    if erro and not spec["planejador_desconta_parada"]:
        s.achado("Z02", "alta", "O contrato não diz que os dias de fábrica parada não contam como dias de produção: a data limite do pedido sai tarde demais",
                 f"{erro} de {n} cenários; erro médio de {sum(erro_dias)/len(erro_dias):.0f} dias", "telas_3 (planejador de prazos), dados_02 (feriado)",
                 "o planejador pula os períodos de `feriado` com tipo parada de fábrica ao contar a produção")
        s.achados["Z02"]["ocorrencias"] = erro
    return s
