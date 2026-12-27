"""S09 — Pedido, alocação, embarque parcial e duas pessoas mexendo ao mesmo tempo.

Parte 1: pedidos com itens saem em um ou mais embarques, com a quantidade embarcada variando dentro da
tolerância. Confere se a soma alocada respeita o saldo e se as parcelas geradas pelo pedido batem com o
que de fato se deve pagar pela invoice.
Parte 2: duas pessoas alocam o mesmo item ao mesmo tempo, e duas pessoas movem o mesmo cartão com o
quadro desatualizado. Percorre todas as ordens possíveis das leituras e gravações.
"""
import itertools
import random
from decimal import Decimal as D
from base import Sim


def rodar(spec, n=8000, semente=41):
    s = Sim("S09", "Pedido, alocação, embarque parcial e uso simultâneo",
            [f"{n} pedidos: tolerância de quantidade de 0%, 3%, 5% ou 10%; 25% saem em dois ou três embarques; quantidade embarcada varia dentro da tolerância.",
             "Uso simultâneo: todas as ordens possíveis de 'ler saldo' e 'gravar' entre duas sessões; e dois usuários movendo o mesmo cartão."])
    rnd = random.Random(semente)
    dif_saldo = parciais = 0
    dif_valor = D(0)
    for _ in range(n):
        s.cenarios += 1
        qtd = rnd.choice([500, 1000, 2000, 5000])
        preco = D(str(round(rnd.uniform(0.8, 25), 2)))
        tol = rnd.choice([0, 3, 5, 10])
        sinal_pct = rnd.choice([30, 30, 50])
        total = qtd * preco
        sinal = (total * sinal_pct / 100).quantize(D("0.01"))
        saldo_gerado = total - sinal
        n_emb = rnd.choices([1, 2, 3], [75, 18, 7])[0]
        embarcado = int(qtd * (1 + rnd.uniform(-tol, tol) / 100))
        invoice_total = embarcado * preco
        s.verificacoes += 1
        if invoice_total - sinal != saldo_gerado:
            dif_saldo += 1
            dif_valor += abs((invoice_total - sinal) - saldo_gerado)
        if n_emb > 1:
            parciais += 1
    if dif_saldo and not spec["saldo_pela_invoice"]:
        s.achado("E01", "alta", "As parcelas nascem do valor do pedido; a quantidade embarcada varia dentro da tolerância e o saldo a pagar é o da invoice",
                 f"{dif_saldo} de {n} pedidos ({100*dif_saldo/n:.0f}%); diferença média de US$ {dif_valor/dif_saldo:.2f} entre o saldo gerado e o devido",
                 "dados_09 (pagamento_exterior), dados_11", "ao aprovar a invoice, recalcular o saldo: invoice menos sinal já pago; diferença acima da tolerância abre divergência")
        s.achados["E01"]["ocorrencias"] = dif_saldo

    # uso simultâneo: alocação do mesmo item por duas sessões
    estouros = ordens = 0
    for saldo, q1, q2 in itertools.product([1000], [400, 700, 1000], [400, 700, 1000]):
        passos = ["L1", "G1", "L2", "G2"]
        for ordem in set(itertools.permutations(passos)):
            if ordem.index("L1") > ordem.index("G1") or ordem.index("L2") > ordem.index("G2"):
                continue
            ordens += 1
            s.cenarios += 1
            alocado = 0
            lido = {}
            for p in ordem:
                sess = p[1]
                q = q1 if sess == "1" else q2
                if p[0] == "L":
                    lido[sess] = alocado if not spec["alocacao_com_trava"] else None
                else:
                    visto = lido[sess] if lido[sess] is not None else alocado
                    if visto + q <= saldo:
                        alocado += q
            s.verificacoes += 1
            if alocado > saldo:
                estouros += 1
    if estouros:
        s.achado("E02", "alta", "Duas pessoas alocando o mesmo item do pedido ao mesmo tempo passam do saldo: a função lê o saldo e grava sem travar a linha",
                 f"{estouros} de {ordens} ordens possíveis terminam com mais quantidade alocada do que pedida", "dados_11 (alocar_item_pedido)",
                 "travar a linha do item do pedido antes de conferir o saldo")
        s.achados["E02"]["ocorrencias"] = estouros

    # uso simultâneo: dois usuários movem o mesmo cartão com o quadro desatualizado
    errados = pulos = casos = 0
    for etapa in range(2, 13):
        for alvo_a, alvo_b in itertools.product([etapa + 1, etapa - 1], [etapa + 1, etapa - 1]):
            casos += 1
            s.cenarios += 1
            atual = alvo_a                     # A move primeiro; B ainda vê o cartão em `etapa`
            s.verificacoes += 1
            if spec["mover_confere_origem"]:
                continue                       # recusado: o cartão já não está onde B viu
            pretendido = alvo_b - etapa        # o passo que B quis dar
            efetivo = alvo_b - atual           # o passo que o sistema executa
            if efetivo != pretendido:
                errados += 1
                if abs(efetivo) > 1:
                    pulos += 1
    if errados:
        s.achado("E03", "alta", "Dois usuários movem o mesmo cartão: o pedido do segundo, feito com o quadro desatualizado, é executado a partir de outra etapa",
                 f"{errados} de {casos} combinações têm efeito diferente do pretendido; em {pulos} o cartão anda duas etapas de uma vez "
                 "(A volta de 'sinal' para 'pedido', B, que ainda via 'sinal', avança para 'produção': o cartão sai de 'pedido' direto para 'produção')",
                 "dados_11 (mover_processo_etapa), telas_1 (/processos)", "a função recebe a etapa de onde o usuário viu o cartão e recusa se já mudou")
        s.achados["E03"]["ocorrencias"] = errados
    s.verificacoes += 1
    if not spec["pular_etapas_definido"]:
        s.achado("E04", "media", "Mover o cartão mais de uma etapa de uma vez: o contrato não diz se pode, nem o que acontece com os itens obrigatórios das etapas puladas",
                 "arrastar de 'pedido' direto para 'produção', sem passar por 'sinal'", "dados_11 (mover_processo_etapa)",
                 "avanço normal só para a próxima etapa que se aplica; pular exige forçar, e os itens das etapas puladas entram como pendência")
    s.medida("pedidos com embarque parcial", parciais)
    s.medida("ordens de leitura e gravação percorridas", ordens)
    s.medida("combinações de dois usuários no mesmo cartão", casos)
    return s
