"""S07 — Limite do Radar: dois anos de compras, dia a dia.

Cada cenário é uma empresa com habilitação limitada (US$ 50 mil ou US$ 150 mil por seis meses) e uma
fila de compras ao longo de 24 meses. A pergunta do dia a dia é "esta compra cabe?". Roda a conta com
as leituras que o contrato deixa abertas e conta em quantas compras a resposta muda.
Base legal usada: IN RFB 1.984/2020, art. 17, como está em pesquisa/09, seção 5.
"""
import datetime as dt
import random
from base import Sim


def menos_meses(d, m):
    y, mo = d.year, d.month - m
    while mo <= 0:
        mo += 12
        y -= 1
    dia = min(d.day, [31, 29 if y % 4 == 0 else 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31][mo - 1])
    return dt.date(y, mo, dia)


def rodar(spec, n=4000, semente=23):
    s = Sim("S07", "Limite do Radar",
            [f"{n} empresas simuladas, 24 meses, de 6 a 22 compras cada. 70% das compras diretas, 15% conta e ordem, 15% encomenda; 5% são amostras sem cobertura cambial.",
             "Valor aduaneiro de 12% a 30% acima do valor da mercadoria na origem.",
             "Regra da norma: conta o valor aduaneiro das declarações registradas em seis meses consecutivos; vale para o adquirente na conta e ordem "
             "e para o encomendante na encomenda; importação sem cobertura cambial não conta."])
    rnd = random.Random(semente)
    d_base = d_janela = d_encomenda = d_amostra = d_matriz = d_data = 0
    compras_total = 0
    ini = dt.date(2027, 1, 4)
    for _ in range(n):
        s.cenarios += 1
        limite = rnd.choice([50000, 150000])
        tem_filial = rnd.random() < 0.15
        compras = []
        for _c in range(rnd.randint(6, 22)):
            fob = rnd.choice([3000, 6000, 9000, 14000, 22000, 30000, 45000])
            va = round(fob * rnd.uniform(1.12, 1.30))
            previsto = ini + dt.timedelta(days=rnd.randint(0, 720))
            registro = previsto + dt.timedelta(days=rnd.choice([0, 0, 3, 7, 15, 30, 45]))
            compras.append(dict(fob=fob, va=va, previsto=previsto, registro=registro,
                                modalidade=rnd.choices(["direta", "conta_e_ordem", "encomenda"], [70, 15, 15])[0],
                                amostra=rnd.random() < 0.05, filial=tem_filial and rnd.random() < 0.4))
        compras.sort(key=lambda c: c["registro"])
        for i, c in enumerate(compras):
            compras_total += 1
            ant = compras[:i]

            def usado(base="va", janela="meses", conta_enc=True, conta_amostra=False, junta_filial=True, data="registro"):
                tot = 0
                ref = c[data]
                for a in ant:
                    if a["amostra"] and not conta_amostra:
                        continue
                    if a["modalidade"] == "encomenda" and not conta_enc:
                        continue
                    if not junta_filial and a["filial"] != c["filial"]:
                        continue
                    inicio = menos_meses(ref, 6) if janela == "meses" else ref - dt.timedelta(days=180)
                    if inicio < a[data] <= ref:
                        tot += a[base]
                return tot

            certo = usado() + c["va"] <= limite
            s.verificacoes += 6
            if (usado(base="fob") + c["fob"] <= limite) != certo:
                d_base += 1
            if (usado(janela="dias") + c["va"] <= limite) != certo:
                d_janela += 1
            if (usado(conta_enc=False) + (0 if c["modalidade"] == "encomenda" else c["va"]) <= limite) != certo:
                d_encomenda += 1
            if (usado(conta_amostra=True) + c["va"] <= limite) != certo:
                d_amostra += 1
            if tem_filial and (usado(junta_filial=False) + c["va"] <= limite) != certo:
                d_matriz += 1
            if (usado(data="previsto") + c["va"] <= limite) != certo:
                d_data += 1
    pct = lambda x: f"{x} de {compras_total} compras ({100*x/compras_total:.1f}%)"
    if not spec["radar_base_valor_aduaneiro"]:
        s.achado("D01", "alta", "Radar: o contrato não diz que o limite conta pelo valor aduaneiro; contando pelo valor da mercadoria, a resposta 'cabe' sai errada",
                 pct(d_base), "dados_08 (radar_movimento), dados_11 (radar_saldo)", "valor aduaneiro em dólar, como manda o art. 17, §1º")
        s.achados["D01"]["ocorrencias"] = d_base
    if not spec["radar_encomenda_conta"]:
        s.achado("D02", "bloqueio", "Radar: o manual diz que na encomenda só é preciso estar habilitado; a norma diz que o limite também vale para o encomendante",
                 pct(d_encomenda) + " mudam de resposta se a encomenda não for contada", "05_MANUAL §1.1, dados_06 (consome_radar)",
                 "corrigir a tabela de modalidades: a encomenda consome o limite do encomendante; trading não é saída para estourar o limite")
        s.achados["D02"]["ocorrencias"] = d_encomenda
    if not spec["radar_janela_definida"]:
        s.achado("D03", "media", "Radar: 'seis meses' pode ser lido como seis meses de calendário ou 180 dias; a resposta muda na borda da janela",
                 pct(d_janela), "dados_11 (radar_saldo, vw_radar_uso)", "seis meses de calendário contados para trás da data, e margem de segurança configurável")
        s.achados["D03"]["ocorrencias"] = d_janela
    if not spec["radar_amostra_fora"]:
        s.achado("D04", "media", "Radar: amostra sem cobertura cambial não conta no limite, mas nada no contrato desmarca `consome_radar` nesse caso",
                 pct(d_amostra), "dados_06 (processo_importacao.consome_radar), dados_11 (criar_processo)", "campo de cobertura cambial no processo; sem cobertura, não consome")
        s.achados["D04"]["ocorrencias"] = d_amostra
    if not spec["radar_por_matriz"]:
        s.achado("D05", "alta", "Radar: a habilitação é da empresa inteira; com filial cadastrada como outra linha, cada uma mostra um saldo próprio e a soma estoura",
                 pct(d_matriz), "dados_03 (empresa.matriz_id), dados_11 (radar_saldo)", "radar_saldo soma matriz e filiais")
        s.achados["D05"]["ocorrencias"] = d_matriz
    if not spec["radar_data_registro"]:
        s.achado("D06", "media", "Radar: a compra entra na janela pela data do registro da declaração; a data prevista escorrega e o valor muda de janela",
                 pct(d_data) + " mudam de resposta entre a data prevista e a data real do registro", "dados_08 (radar_movimento), dados_11 (recalcular_previsoes_processo)",
                 "ao mudar a previsão de chegada, mover a data prevista do movimento; ao registrar, trocar pelo valor e pela data reais")
        s.achados["D06"]["ocorrencias"] = d_data
    s.medida("compras avaliadas", compras_total)
    return s
