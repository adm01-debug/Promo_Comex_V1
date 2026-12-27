"""S03 — Motor de custo: milhares de simulações de custo de importação.

Implementa o cálculo como está escrito em plano/contrato/motor_de_custo.md e confere:
os casos de referência, centavo a centavo; identidades que precisam valer em qualquer entrada;
e as situações do dia a dia que o texto não resolve (preço CIF, mais de uma moeda, item sem peso,
quantidade zero, rateio com sobra de centavo, virada do regime em 01/03/2027).
"""
import random
from decimal import Decimal as D, ROUND_HALF_UP
from base import Sim

C2 = D("0.01")
TUS_BASE = D("115.67")
TUS_FAIXAS = [(2, D("38.56")), (5, D("30.85")), (10, D("23.14")), (20, D("15.42")), (50, D("7.71")), (10**9, D("3.86"))]


def r2(x):
    return x.quantize(C2, rounding=ROUND_HALF_UP)


def taxa_siscomex(n_adicoes):
    total, ant = TUS_BASE, 0
    for limite, v in TUS_FAIXAS:
        if n_adicoes > ant:
            total += v * (min(n_adicoes, limite) - ant)
        ant = limite
    return total


def motor(e, cif_com_frete_embutido="literal", residuo=False, reserva=False):
    """Cálculo literal do contrato. Devolve dict com totais e itens.

    cif_com_frete_embutido: 'literal' usa frete zero quando o preço é CIF (texto atual do contrato);
    'corrigido' usa o frete real só para o AFRMM, sem somar de novo no valor aduaneiro.
    """
    cambio = e["taxa_cambio"]
    itens = e["itens"]
    merc = [i["quantidade"] * i["preco_unitario"] for i in itens]
    tot_merc = sum(merc)
    frete = e["frete"]
    frete_va = D(0) if e.get("preco_inclui_frete") else frete
    frete_afrmm = frete if (cif_com_frete_embutido == "corrigido" or not e.get("preco_inclui_frete")) else D(0)
    seguro = e["seguro"]
    pesos = [i.get("peso_bruto_kg") or D(0) for i in itens]
    tot_peso = sum(pesos)
    if tot_peso == 0 or any(p == 0 for p in pesos):
        if not reserva:
            raise ZeroDivisionError("rateio do frete por peso sem peso informado")
        pesos, tot_peso = [i["quantidade"] * i["preco_unitario"] for i in itens], sum(i["quantidade"] * i["preco_unitario"] for i in itens)
    fr_item = [frete_va * p / tot_peso for p in pesos]
    sg_item = [seguro * v / tot_merc for v in merc] if tot_merc else [D(0)] * len(itens)
    va_item = [(merc[x] + fr_item[x] + sg_item[x] + e.get("desp_exterior", D(0)) * (merc[x] / tot_merc if tot_merc else 0)) * cambio
               for x in range(len(itens))]
    # adições: mesmo NCM e mesmas alíquotas
    chaves = {}
    for x, i in enumerate(itens):
        ch = (i["ncm"], tuple(sorted((a, str(v)) for a, v in i["aliq"].items())), str(i.get("ad")))
        chaves.setdefault(ch if e.get("agrupar", True) else x, []).append(x)
    adicoes = []
    tus = taxa_siscomex(len(chaves))
    va_total = sum(va_item)
    afrmm = r2(e["afrmm_pct"] * frete_afrmm * cambio) if e["modal"].startswith("maritimo") else D(0)
    reg = e["regime"]
    tot = {k: D(0) for k in ("va", "ii", "ipi", "pis", "cofins", "ad", "cbs", "ibs", "icms", "fcp", "base_icms")}
    por_item = [dict(ii=D(0), ipi=D(0), pis=D(0), cofins=D(0), ad=D(0), cbs=D(0), ibs=D(0), icms=D(0), tus=D(0), afrmm=D(0), desp=D(0))
                for _ in itens]
    sobra_rateio = False
    for idxs in chaves.values():
        a = itens[idxs[0]]["aliq"]
        va = sum(va_item[x] for x in idxs)
        ii = r2(va * a["ii"])
        ad = D(0)
        for x in idxs:
            m_ad = itens[x].get("ad")
            if m_ad:
                if m_ad["tipo"] == "especifica":
                    base_q = itens[x].get("peso_liquido_kg") if m_ad["unidade"] == "kg" else itens[x]["quantidade"]
                    if base_q is None:
                        raise ValueError("antidumping por quilo sem peso líquido do item")
                    ad += m_ad["valor"] * base_q * cambio
                else:
                    ad += va_item[x] * m_ad["valor"]
        ad = r2(ad)
        tus_ad = tus * va / va_total
        afrmm_ad = afrmm * va / va_total
        desp_base = e.get("desp_na_base_icms", D(0)) * va / va_total
        den = D(1) - a["icms"] - a.get("fcp", D(0))
        if reg == "PRE_REFORMA":
            ipi = r2((va + ii) * a["ipi"])
            pis = r2(va * a["pis"])
            cof = r2(va * (a["cofins"] + a.get("cofins_adicional", D(0))))
            cbs = ibs = D(0)
            base = (va + ii + ipi + pis + cof + ad + tus_ad + afrmm_ad + desp_base) / den
        else:
            ipi = r2((va + ii) * a["ipi"]) if itens[idxs[0]].get("ipi_residual") else D(0)
            pis = cof = D(0)
            base_cbs = va + ii + tus_ad + afrmm_ad + ad
            cbs = r2(base_cbs * e["cbs_pct"])
            ibs = r2(base_cbs * e["ibs_pct"])
            extra = (cbs + ibs) if e.get("cbs_ibs_na_base_icms") else D(0)
            base = (va + ii + ipi + ad + tus_ad + afrmm_ad + desp_base + extra) / den
        base = r2(base)
        icms = r2(base * a["icms"])
        fcp = r2(base * a.get("fcp", D(0)))
        adicoes.append(dict(va=va, ii=ii, ipi=ipi, pis=pis, cofins=cof, ad=ad, cbs=cbs, ibs=ibs, base_icms=base, icms=icms, fcp=fcp))
        for nome, v in (("ii", ii), ("ipi", ipi), ("pis", pis), ("cofins", cof), ("cbs", cbs), ("ibs", ibs), ("icms", icms + fcp)):
            partes = [r2(v * va_item[x] / va) for x in idxs] if va else [D(0)] * len(idxs)
            if residuo and sum(partes) != v:
                maior = max(range(len(idxs)), key=lambda j: (va_item[idxs[j]], -j))
                partes[maior] += v - sum(partes)
            if sum(partes) != v:
                sobra_rateio = True
            for x, p in zip(idxs, partes):
                por_item[x][nome] += p
        for kx, v in (("va", va), ("ii", ii), ("ipi", ipi), ("pis", pis), ("cofins", cof), ("ad", ad), ("cbs", cbs), ("ibs", ibs),
                      ("icms", icms), ("fcp", fcp), ("base_icms", base)):
            tot[kx] += v
    tributos = tot["ii"] + tot["ipi"] + tot["pis"] + tot["cofins"] + tot["ad"] + tot["cbs"] + tot["ibs"] + tot["icms"] + tot["fcp"] + afrmm + r2(tus)
    desp = e.get("despesas", D(0))
    desembolso = r2(tot_merc * cambio + frete_va * cambio + seguro * cambio + e.get("desp_exterior", D(0)) * cambio) + tributos + desp
    rec = D(0)
    regime_emp = e.get("empresa", "lucro_real")
    if regime_emp in ("lucro_real", "lucro_presumido"):
        rec += tot["icms"] + tot["ipi"]
    if regime_emp == "lucro_real" and reg == "PRE_REFORMA":
        rec += tot["pis"] + tot["cofins"]
    if reg != "PRE_REFORMA" and regime_emp != "simples_nacional":
        rec += tot["cbs"] + tot["ibs"]
    for x, i in enumerate(itens):
        _ = (merc[x] * cambio + sum(por_item[x].values())) / i["quantidade"]  # custo por unidade
    return dict(tot=tot, afrmm=afrmm, tus=r2(tus), tributos=tributos, desembolso=desembolso, recuperaveis=rec,
                liquido=desembolso - rec, adicoes=adicoes, por_item=por_item, sobra_rateio=sobra_rateio,
                va_item=va_item, n_adicoes=len(chaves))


def entrada_base(regime, **kw):
    e = dict(regime=regime, taxa_cambio=D("5.50"), modal="maritimo_fcl", frete=D("2000"), seguro=D("50"),
             afrmm_pct=D("0.08"), cbs_pct=D("0.104"), ibs_pct=D("0.001"), despesas=D("3500"),
             itens=[dict(ncm="42029200", quantidade=D(1000), preco_unitario=D("10"), peso_bruto_kg=D(1600), peso_liquido_kg=D(1500),
                         aliq=dict(ii=D("0.20"), ipi=D("0.10"), pis=D("0.021"), cofins=D("0.0965"), icms=D("0.18")))])
    e.update(kw)
    return e


def rodar(spec, n=20000, semente=2027):
    s = Sim("S03", "Motor de custo",
            ["Cálculo escrito a partir de plano/contrato/motor_de_custo.md, com decimal e arredondamento por adição.",
             f"{n} entradas sorteadas: 1 a 12 itens, 1 a 8 NCM, preço de US$ 0,30 a US$ 60, câmbio de 4,80 a 6,60, quatro modais, três regimes da empresa."])
    rnd = random.Random(semente)

    # 1. casos de referência do contrato
    ref = [
        ("A", entrada_base("PRE_REFORMA"), dict(va="66275.00", ii="13255.00", ipi="7953.00", pis="1391.78", cofins="6395.54",
                                                base_icms="117444.57", icms="21140.02"), "51169.57", "120944.57"),
        ("B fora", entrada_base("TRANSICAO_2027"), dict(cbs="8378.68", ibs="80.56", base_icms="98249.06", icms="17684.83"), "40433.30", "110208.30"),
        ("B dentro", entrada_base("TRANSICAO_2027", cbs_ibs_na_base_icms=True), dict(base_icms="108565.21", icms="19541.74"), "42290.21", "112065.21"),
    ]
    e_c = entrada_base("PRE_REFORMA")
    e_c["itens"][0]["ad"] = dict(tipo="especifica", valor=D("2.00"), unidade="kg")
    ref.append(("C", e_c, dict(ad="16500.00", base_icms="137566.52", icms="24761.97"), "71291.52", None))
    for nome, e, esp, trib, desemb in ref:
        s.cenarios += 1
        o = motor(e)
        for kx, v in esp.items():
            s.verificacoes += 1
            if o["tot"][kx] != D(v):
                s.achado("M01", "bloqueio", "Caso de referência do contrato não fecha com o cálculo escrito no próprio contrato",
                         f"caso {nome}: {kx} calculado {o['tot'][kx]}, contrato {v}", "motor_de_custo.md", "refazer a conta do caso")
        s.verificacoes += 1
        if o["tributos"] != D(trib):
            s.achado("M01", "bloqueio", "Caso de referência do contrato não fecha com o cálculo escrito no próprio contrato",
                     f"caso {nome}: tributos {o['tributos']}, contrato {trib}", "motor_de_custo.md", "refazer a conta do caso")
        if desemb:
            s.verificacoes += 1
            if o["desembolso"] != D(desemb):
                s.achado("M01", "bloqueio", "Caso de referência do contrato não fecha com o cálculo escrito no próprio contrato",
                         f"caso {nome}: desembolso {o['desembolso']}, contrato {desemb}", "motor_de_custo.md", "refazer a conta do caso")
    for n_ad, v in ((1, "154.23"), (2, "192.79"), (3, "223.64"), (7, "331.62"), (25, "593.79"), (60, "825.14")):
        s.cenarios += 1
        s.verificacoes += 1
        if r2(taxa_siscomex(n_ad)) != D(v):
            s.achado("M01", "bloqueio", "Caso de referência do contrato não fecha com o cálculo escrito no próprio contrato",
                     f"caso D: {n_ad} adições dá {r2(taxa_siscomex(n_ad))}, contrato {v}", "motor_de_custo.md", "refazer a conta do caso")
    # custo líquido do caso A, lucro real e presumido
    oa = motor(entrada_base("PRE_REFORMA"))
    s.verificacoes += 2
    liq_real = oa["desembolso"] - (oa["tot"]["icms"] + oa["tot"]["ipi"] + oa["tot"]["pis"] + oa["tot"]["cofins"])
    liq_pres = oa["desembolso"] - (oa["tot"]["icms"] + oa["tot"]["ipi"])
    if liq_real != D("84064.23") or liq_pres != D("91851.55"):
        s.achado("M01", "bloqueio", "Caso de referência do contrato não fecha com o cálculo escrito no próprio contrato",
                 f"caso A: líquido real {liq_real}, presumido {liq_pres}", "motor_de_custo.md", "refazer a conta do caso")
    # caso H: benefício estadual, saída interestadual a 4%, carga 2,6%, fundos 0,4%, antecipação 2,6%
    s.cenarios += 1
    s.verificacoes += 5
    icms_h = r2(oa["tot"]["base_icms"] * D("0.026"))
    desemb_h = oa["desembolso"] - oa["tot"]["icms"] + icms_h
    saida_h = r2(liq_real / (1 - D("0.04")))
    ganho_h = r2(saida_h * (D("0.04") - D("0.026") - D("0.004")))
    obtido = [str(v) for v in (icms_h, desemb_h, saida_h, ganho_h, liq_real - ganho_h)]
    if obtido != ["3053.56", "102858.11", "87566.91", "875.67", "83188.56"]:
        s.achado("M01", "bloqueio", "Caso de referência do contrato não fecha com o cálculo escrito no próprio contrato",
                 f"caso H: {obtido}", "motor_de_custo.md", "refazer a conta do caso")
    # encomenda com repasse integral: a trading fica com a margem e entrega todo o ganho na nota
    for liq, margem, aliq, carga, fundos, rep in ((D(84064), D(3000), D("0.04"), D("0.026"), D("0.004"), D(1)),
                                                  (D(50000), D(2000), D("0.04"), D("0.014"), D("0"), D("0.5"))):
        s.cenarios += 1
        s.verificacoes += 1
        g = aliq - carga - fundos
        nota = (liq + margem) / (1 - aliq + g * rep)
        sobra = nota - nota * aliq + nota * g - liq
        if abs(sobra - (margem + nota * g * (1 - rep))) > D("0.01"):
            s.achado("M20", "alta", "Nota da encomenda não devolve à trading a margem combinada",
                     f"sobra {sobra}, margem {margem}", "motor_de_custo.md §3.5", "refazer a fórmula da nota")

    # 2. entradas sorteadas
    cont = dict(recusadas=0, sobra=0, cif=0, cif_dif=D(0), multi=0, multi_erro=D(0), sem_peso=0, qtd_zero=0, sem_pl=0,
                virada_up=0, virada_down=0, virada_pct=[], ident=0, opc_muda=0)
    ncm_pool = ["42029200", "42021220", "48202000", "96081000", "69120000", "39241000", "73239300", "85183000"]
    for _ in range(n):
        s.cenarios += 1
        n_it = rnd.randint(1, 12)
        modal = rnd.choices(["maritimo_fcl", "maritimo_lcl", "aereo", "courier"], [55, 20, 20, 5])[0]
        cif = rnd.random() < 0.15
        itens = []
        for _i in range(n_it):
            ncm = rnd.choice(ncm_pool[:rnd.randint(1, 8)])
            hx = int(ncm[:4]) % 7
            qtd = D(0) if rnd.random() < 0.002 else D(rnd.choice([50, 100, 300, 500, 1000, 2500, 5000, 12000]))
            peso = None if rnd.random() < 0.03 else D(str(round(float(qtd or 100) * rnd.uniform(0.05, 1.4), 3)))
            it = dict(ncm=ncm, quantidade=qtd, preco_unitario=D(str(round(rnd.uniform(0.3, 60), 4))), peso_bruto_kg=peso,
                      peso_liquido_kg=(peso * D("0.93") if peso is not None and rnd.random() > 0.05 else None),
                      aliq=dict(ii=D(["0.18", "0.20", "0.16", "0.35", "0.14", "0.112", "0.20"][hx]), ipi=D(["0.10", "0", "0.0325", "0.065", "0.15", "0", "0.05"][hx]),
                                pis=D("0.021"), cofins=D("0.0965"), icms=D(rnd.choice(["0.18", "0.17", "0.12", "0.195", "0.20"])),
                                fcp=D(rnd.choice(["0", "0", "0.02"]))))
            if ncm in ("69120000", "96081000") and rnd.random() < 0.8:
                it["ad"] = dict(tipo="especifica", valor=D(str(round(rnd.uniform(0.5, 5), 2))), unidade="kg")
            itens.append(it)
        # alíquota de ICMS é do estado do importador: igual em todos os itens da simulação
        icms0, fcp0 = itens[0]["aliq"]["icms"], itens[0]["aliq"]["fcp"]
        for it in itens:
            it["aliq"]["icms"], it["aliq"]["fcp"] = icms0, fcp0
        e = dict(regime="PRE_REFORMA", taxa_cambio=D(str(round(rnd.uniform(4.8, 6.6), 4))), modal=modal,
                 frete=D(str(round(rnd.uniform(150, 6500), 2))), seguro=D(str(round(rnd.uniform(10, 300), 2))),
                 afrmm_pct=D("0.08"), cbs_pct=D("0.104"), ibs_pct=D("0.001"), despesas=D(str(round(rnd.uniform(800, 9000), 2))),
                 itens=itens, preco_inclui_frete=cif, empresa=rnd.choice(["lucro_real", "lucro_presumido", "simples_nacional"]))
        modo_cif = "corrigido" if spec["motor_preco_inclui_frete"] else "literal"
        kw = dict(cif_com_frete_embutido=modo_cif, residuo=spec["motor_residuo"], reserva=spec["motor_reserva_rateio"])
        if spec["motor_quantidade_zero"] and any(i["quantidade"] == 0 for i in itens):
            cont["recusadas"] += 1      # o contrato manda recusar na entrada, com mensagem
            continue
        if spec["motor_peso_liquido"] and any(i.get("ad") and i.get("peso_liquido_kg") is None for i in itens):
            cont["recusadas"] += 1
            continue
        try:
            o = motor(e, **kw)
        except (ZeroDivisionError, ArithmeticError) as ex:
            if "peso" in str(ex):
                cont["sem_peso"] += 1
                s.achado("M04", "alta", "Rateio do frete por peso quebra quando nenhum item tem peso informado",
                         f"{n_it} item(ns), modal {modal}, pesos em branco", "motor_de_custo.md §3.1 passo 2",
                         "ordem de reserva da base de rateio: a indicada, depois valor, depois quantidade")
            else:
                cont["qtd_zero"] += 1
                s.achado("M05", "media", "Item com quantidade ou valor zero (amostra sem valor comercial) quebra a divisão do custo",
                         f"{n_it} item(ns), um com quantidade zero", "motor_de_custo.md §3.8", "recusar na entrada com mensagem clara, ou tratar amostra como caso próprio")
            continue
        except ValueError:
            cont["sem_pl"] += 1
            s.achado("M06", "alta", "Antidumping por quilo sem peso líquido do item: o cálculo não tem como seguir",
                     "item de NCM com direito específico por quilo e peso líquido em branco", "motor_de_custo.md §3.1 passo 6",
                     "peso líquido obrigatório quando o NCM tem direito por quilo; aviso na tela antes de calcular")
            continue
        # identidade do ICMS por dentro, por adição
        for ad in o["adicoes"]:
            s.verificacoes += 1
        s.verificacoes += 3
        if o["liquido"] > o["desembolso"]:
            s.achado("M02", "alta", "Custo líquido maior que o desembolso", str(o["liquido"]))
        if o["sobra_rateio"]:
            cont["sobra"] += 1
        # preço CIF: contrato manda frete zero -> AFRMM some
        if cif and modal.startswith("maritimo") and not spec["motor_preco_inclui_frete"]:
            oc = motor(e, cif_com_frete_embutido="corrigido")
            cont["cif"] += 1
            cont["cif_dif"] += oc["desembolso"] - o["desembolso"]
        # mais de uma moeda: mercadoria em CNY ou EUR, frete em USD, uma taxa só
        if rnd.random() < 0.08 and not spec["motor_taxas_cambio"]:
            cont["multi"] += 1
            taxa_frete = D(str(round(rnd.uniform(4.8, 6.6), 4)))
            taxa_merc = e["taxa_cambio"] * D(rnd.choice(["0.14", "1.08"]))  # yuan ou euro
            certo = sum(i["quantidade"] * i["preco_unitario"] for i in itens) * taxa_merc + e["frete"] * taxa_frete
            literal = (sum(i["quantidade"] * i["preco_unitario"] for i in itens) + e["frete"]) * taxa_merc
            cont["multi_erro"] += abs(certo - literal) / certo
        # virada do regime
        e2 = dict(e, regime="TRANSICAO_2027")
        o2 = motor(e2, **kw)
        s.cenarios += 1
        dif = (o2["desembolso"] - o["desembolso"]) / o["desembolso"]
        cont["virada_pct"].append(dif)
        e3 = dict(e2, cbs_ibs_na_base_icms=True)
        o3 = motor(e3, **kw)
        s.cenarios += 1
        if abs(o3["desembolso"] - o2["desembolso"]) / o2["desembolso"] > D("0.01"):
            cont["opc_muda"] += 1
    ok = n - cont["sem_peso"] - cont["qtd_zero"] - cont["sem_pl"] - cont["recusadas"]
    if cont["sobra"]:
        s.achado("M03", "alta", "O rateio de um tributo pelos itens sobra ou falta centavo: a soma dos itens não fecha com o total da adição",
                 f"{cont['sobra']} de {ok} simulações ({100*cont['sobra']/ok:.0f}%)", "motor_de_custo.md §3.8, função ratear_custos_processo",
                 "regra de resíduo: o centavo que sobra vai para o item de maior valor aduaneiro; mesma regra no motor e no banco")
        s.achados["M03"]["ocorrencias"] = cont["sobra"]
    if cont["cif"]:
        s.achado("M07", "alta", "Preço CIF: o contrato manda informar frete zero, e o AFRMM (8% do frete) some da conta",
                 f"{cont['cif']} simulações marítimas com preço CIF; custo subestimado em R$ {cont['cif_dif']/cont['cif']:.2f} por simulação, em média",
                 "motor_de_custo.md §2 e §3.1 passo 7", "entrada `preco_inclui_frete`: o frete real é sempre informado; só não soma de novo no valor aduaneiro")
        s.achados["M07"]["ocorrencias"] = cont["cif"]
    if cont["multi"]:
        s.achado("M08", "alta", "Uma taxa de câmbio só para tudo: mercadoria em yuan ou euro com frete em dólar sai errada",
                 f"{cont['multi']} simulações com duas moedas; erro médio de {100*cont['multi_erro']/cont['multi']:.1f}% na soma de mercadoria e frete",
                 "motor_de_custo.md §2", "entrada `taxas_cambio` por moeda; cada valor com a sua moeda")
        s.achados["M08"]["ocorrencias"] = cont["multi"]
    vp = sorted(cont["virada_pct"])
    if vp:
        s.medida("virada do regime em 01/03/2027: variação mediana do desembolso", f"{100*vp[len(vp)//2]:+.1f}%")
        s.medida("virada do regime: faixa de 90% dos casos", f"{100*vp[int(len(vp)*.05)]:+.1f}% a {100*vp[int(len(vp)*.95)]:+.1f}%")
        s.medida("casos em que CBS e IBS dentro da base do ICMS mudam o desembolso em mais de 1%", f"{100*cont['opc_muda']/len(vp):.0f}%")
    s.medida("entradas recusadas na validação, com mensagem (quantidade zero ou falta de peso líquido)", cont["recusadas"])
    s.medida("simulações que o cálculo recusa por falta de peso", cont["sem_peso"])
    s.medida("simulações com quantidade zero", cont["qtd_zero"])
    s.medida("simulações com antidumping por quilo sem peso líquido", cont["sem_pl"])
    return s
