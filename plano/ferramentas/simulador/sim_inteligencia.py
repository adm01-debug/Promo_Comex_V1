"""S08 — Inteligência de mercado: nomes de fornecedor e registros de embarque do dia a dia.

Parte 1, nomes: pega nomes reais do estudo (HISTORICO.md) e da lista de fábricas de mochila, gera as
grafias que aparecem em conhecimento de embarque e em exportação de fonte paga (abreviação, pontuação,
corte de campo, cidade entre parênteses), e aplica a normalização como o contrato descreve. Mede quantas
grafias da mesma empresa caem em nomes diferentes (trabalho manual na fila) e quantas empresas diferentes
caem no mesmo nome (mistura de fornecedores).

Parte 2, registros: gera embarques e os entrega por uma ou duas fontes, com as diferenças normais entre
fontes (peso arredondado, data de embarque ou de chegada, NCM de 6 ou 8 dígitos, BL presente ou não), e
aplica a chave de deduplicação do contrato. Mede duplicidade e perda.
"""
import csv
import hashlib
import random
import re
import unicodedata
from base import Sim
from contrato import REPO, ler

SUFIXOS_CONTRATO = ["LTDA", "S.A.", "CO.", "LTD", "INC", "IMP. & EXP."]   # lista do contrato; TRADING fica

# Grafias equivalentes que a lista do contrato não cobre.
EQUIVALENTES = [
    (r"\bIMPORT AND EXPORT\b|\bIMP AND EXP\b|\bIMPORT & EXPORT\b|\bIMP & EXP\b|\bIMP\.? ?& ?EXP\.?\b|\bI/E\b", " "),
    (r"\bCOMPANY\b|\bCO\b", " "), (r"\bLIMITED\b|\bLTD\b", " "), (r"\bCORPORATION\b|\bCORP\b|\bINC\b", " "),
    (r"\bCITY\b", " "), (r"\(.*?\)", " "),
]


def sem_acento(t):
    return "".join(c for c in unicodedata.normalize("NFD", t) if unicodedata.category(c) != "Mn")


def normalizar_contrato(nome):
    """Como está em dados_11: maiúsculas, sem acento, sem pontuação, sem os sufixos da lista."""
    t = sem_acento(nome).upper()
    for suf in SUFIXOS_CONTRATO:
        t = re.sub(r"(?<![A-Z])" + re.escape(suf) + r"(?![A-Z])", " ", t)
    t = re.sub(r"[^A-Z0-9 ]", " ", t)
    return re.sub(r"\s+", " ", t).strip()


def normalizar_ampliada(nome):
    t = sem_acento(nome).upper()
    for pad, sub in EQUIVALENTES:
        t = re.sub(pad, sub, t)
    t = re.sub(r"[^A-Z0-9 ]", " ", t)
    t = re.sub(r"\b(LTDA|SA|S A|CO|LTD|INC|IMP|EXP|AND)\b", " ", t)
    return re.sub(r"\s+", " ", t).strip()


def grafias(nome, rnd):
    v = {nome}
    base = nome
    trocas = [("Co., Ltd", "Co Ltd"), ("Co., Ltd", "Co.,Ltd."), ("Co., Ltd", "Company Limited"), ("Co Ltd", "Co., Ltd."),
              ("Co. Ltd.", "Co.,Ltd"), ("Import and Export", "Imp. & Exp."), ("Import and Export", "Imp and Exp"),
              ("Import & Export", "Import and Export"), ("Imp and Exp", "Import & Export"), ("Trading", "Trading"),
              ("Technology", "Tech"), ("Industrial", "Industry")]
    for a, b in trocas:
        if a in base:
            v.add(base.replace(a, b))
    v.add(base.upper())
    v.add(base.upper()[:35].strip())                       # campo cortado no conhecimento de embarque
    v.add(base + " (" + rnd.choice(["Shenzhen", "Yiwu", "Xiamen", "Ningbo"]) + ")")
    v.add(re.sub(r"[.,]", "", base))
    partes = base.split()
    if len(partes) > 3:
        v.add(" ".join([partes[0] + partes[1]] + partes[2:]))   # 'Xin Wang' escrito 'XinWang'
    return v


def nomes_reais():
    nomes = set()
    txt = ler(REPO / "HISTORICO.md")
    for m in re.finditer(r"([A-Z][A-Za-z]+(?: [A-Z][A-Za-z&]+){1,5} (?:Co\.?,? ?Ltd\.?|Co\., Limited|Company Limited))", txt):
        nomes.add(m.group(1).strip())
    arq = REPO / "dados" / "fabricas_mochila_made_in_china.csv"
    if arq.exists():
        with open(arq, encoding="utf-8") as f:
            for linha in csv.DictReader(f):
                n = (linha.get("Fábrica") or "").strip()
                if n:
                    nomes.add(n)
    return sorted(nomes)


def rodar(spec, n=8000, semente=31):
    s = Sim("S08", "Inteligência: nomes de fornecedor e registros de embarque",
            ["Nomes reais: os fornecedores apurados no estudo (HISTORICO.md) e as fábricas de dados/fabricas_mochila_made_in_china.csv.",
             f"{n} embarques sorteados; 40% chegam por duas fontes. Entre fontes: peso arredondado em 50%, data diferente em 30%, NCM de 6 dígitos em 35%, BL ausente em 45%."])
    rnd = random.Random(semente)
    nomes = nomes_reais()
    s.medida("nomes reais usados", len(nomes))
    # ---- parte 1: nomes
    total_graf = separadas = 0
    chave_c, chave_a = {}, {}
    for nome in nomes:
        gs = grafias(nome, rnd)
        s.cenarios += len(gs)
        nc = {normalizar_contrato(g) for g in gs}
        na = {normalizar_ampliada(g) for g in gs}
        total_graf += len(gs)
        separadas += len(nc) - 1
        s.verificacoes += len(gs) * 2
        for x in nc:
            chave_c.setdefault(x, set()).add(nome)
        for x in na:
            chave_a.setdefault(x, set()).add(nome)
    mist_c = sum(1 for v in chave_c.values() if len(v) > 1)
    mist_a = [sorted(v) for v in chave_a.values() if len(v) > 1]
    s.medida("grafias geradas", total_graf)
    s.medida("nomes distintos depois da normalização do contrato", len(chave_c))
    s.medida("nomes distintos com a normalização ampliada", len(chave_a))
    if not spec["normalizacao_ampliada"]:
        s.achado("I01", "alta", "A lista de sufixos do contrato deixa a mesma empresa com vários nomes: cada grafia vira um item na fila de conferência manual",
                 f"{len(nomes)} empresas viram {len(chave_c)} nomes; com a lista ampliada (Import and Export, Company, Limited, cidade entre parênteses) viram {len(chave_a)}",
                 "dados_11 (normalizar_nome_empresa)", "ampliar a lista de equivalências e sugerir a junção por semelhança, com confirmação em lote")
        s.achados["I01"]["ocorrencias"] = len(chave_c) - len(chave_a)
    if mist_a:
        a = s.achado("I02", "media", "Nome cortado em 35 caracteres junta empresas diferentes: a junção automática por nome normalizado misturaria fornecedores",
                     "; ".join(" = ".join(x[:2]) for x in mist_a[:2]), "dados_11 (processar_itens_brutos, resolver_entidade)",
                     "nunca juntar sozinho: nome cortado ou igual a outro vai para a fila com aviso")
        a["ocorrencias"] = len(mist_a)

    # ---- parte 2: registros de embarque
    def chave(r, com_fonte):
        campos = [r["data"], r["imp"], r["exp"], r["ncm"], r["peso"], r["bl"]]
        if com_fonte:
            campos.append(r["fonte"])
        return hashlib.sha256("|".join(str(c) for c in campos).encode()).hexdigest()

    vistos, linhas_gravadas, reais = set(), 0, 0
    perdido_fonte = dup_cross = colisao = reenv_dup = 0
    for i in range(n):
        s.cenarios += 1
        reais += 1
        real = dict(data=rnd.randint(0, 700), imp="XBZ", exp=rnd.choice(nomes) if nomes else "F", ncm=rnd.choice(["42029200", "42021220", "96081000"]),
                    peso=round(rnd.uniform(200, 18000), 1), bl=f"BL{i:06d}")
        fontes = ["A", "B"] if rnd.random() < 0.40 else ["A"]
        chaves_do_real = set()
        for f in fontes:
            r = dict(real, fonte=f, exp=normalizar_contrato(real["exp"]))
            if f == "B":
                if rnd.random() < 0.50:
                    r["peso"] = round(r["peso"])
                if rnd.random() < 0.30:
                    r["data"] += rnd.choice([1, 2, 30, 45])
                if rnd.random() < 0.35:
                    r["ncm"] = r["ncm"][:6]
                if rnd.random() < 0.45:
                    r["bl"] = ""
            k1 = chave(r, spec["dedup_com_fonte"])
            s.verificacoes += 1
            if k1 in vistos:
                if f == "B":
                    perdido_fonte += 1       # igual ao da outra fonte: a segunda observação é recusada
            else:
                vistos.add(k1)
                linhas_gravadas += 1
                chaves_do_real.add(k1)
            # a mesma fonte reenvia o registro com o peso recalculado
            if rnd.random() < 0.08:
                r2 = dict(r, peso=r["peso"] + rnd.choice([0.5, 1, -1]))
                k2 = chave(r2, spec["dedup_com_fonte"])
                s.verificacoes += 1
                if k2 not in vistos:
                    vistos.add(k2)
                    linhas_gravadas += 1
                    reenv_dup += 1
        if len(fontes) == 2 and len(chaves_do_real) == 2:
            dup_cross += 1
    s.medida("embarques reais", reais)
    s.medida("linhas gravadas", linhas_gravadas)
    s.medida("embarques contados duas vezes por virem de duas fontes", dup_cross)
    if not spec["contagem_entre_fontes"]:
        s.achado("I03", "alta", "O mesmo embarque visto por duas fontes vira duas linhas, e `relacao_comercial.qtd_embarques` não diz como contar",
                 f"{dup_cross} de {reais} embarques ficam em dobro ({100*dup_cross/reais:.0f}%); somar as fontes incha o número de embarques de cada fornecedor",
                 "dados_04 (embarque_registro, relacao_comercial), dados_11 (consolidar_relacoes_comerciais)",
                 "chave com a fonte; contagem por fonte lado a lado; número principal = o da fonte com mais registros no período")
        s.achados["I03"]["ocorrencias"] = dup_cross
    if perdido_fonte and not spec["dedup_com_fonte"]:
        s.achado("I04", "media", "Chave de deduplicação sem a fonte: quando duas fontes trazem o registro idêntico, a segunda é recusada e o sistema deixa de saber que ela também viu",
                 f"{perdido_fonte} registros recusados", "dados_04 (embarque_registro.hash_dedup)", "incluir a fonte na chave")
        s.achados["I04"]["ocorrencias"] = perdido_fonte
    if reenv_dup and not spec["dedup_id_externo"]:
        s.achado("I05", "media", "Quando a fonte reenvia o mesmo registro com o peso corrigido, a chave muda e o embarque duplica dentro da mesma fonte",
                 f"{reenv_dup} duplicatas", "dados_04 (embarque_registro)", "quando a fonte dá identificador próprio, ele é a chave; a chave calculada fica para fonte sem identificador")
        s.achados["I05"]["ocorrencias"] = reenv_dup
    return s
