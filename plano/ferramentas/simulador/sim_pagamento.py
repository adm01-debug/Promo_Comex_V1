"""S04 — Pagamento ao exterior e troca de conta bancária: todas as sequências possíveis.

Percorre, para cada composição de equipe, todas as sequências de ações que as regras do contrato
permitem (cadastrar conta, alterar, verificar, liberar, fechar câmbio, enviar) e procura:
- dinheiro enviado para conta não verificada;
- uma pessoa só incluindo ou alterando a conta e verificando a própria alteração;
- pagamento acima da alçada liberado por uma pessoa só;
- equipe que não consegue pagar de jeito nenhum.

Onde o texto do contrato admite duas leituras, as duas são percorridas.
"""
import collections
import itertools
from base import Sim

EQUIPES = {
    "dono (administrador e diretor), comprador, financeiro": {"dono": {"administrador", "diretor"}, "comp": {"comprador"}, "fin": {"financeiro"}},
    "dono (administrador e diretor) e comprador, sem financeiro": {"dono": {"administrador", "diretor"}, "comp": {"comprador"}},
    "dono faz tudo (administrador, diretor, financeiro) e comprador": {"dono": {"administrador", "diretor", "financeiro"}, "comp": {"comprador"}},
    "dois financeiros, diretor, comprador, administrador de TI": {"fin1": {"financeiro"}, "fin2": {"financeiro"}, "dir": {"diretor"}, "comp": {"comprador"}, "ti": {"administrador"}},
    "um financeiro, um diretor, um comprador, sem administrador no dia a dia": {"fin": {"financeiro"}, "dir": {"diretor"}, "comp": {"comprador"}},
    "uma pessoa só com todos os papéis": {"dono": {"administrador", "diretor", "financeiro", "comprador"}},
}

Estado = collections.namedtuple("Estado", "conta verificada criou alterou status cond aprov fez_conta_e_verificou enviou_sem_verificar liberou_sozinho")


def acoes(e, equipe, spec, acima_alcada):
    """Gera (descricao, novo_estado) para cada ação que o contrato permite neste estado."""
    out = []
    pode_conta = [u for u, p in equipe.items() if p & {"financeiro", "administrador"}]
    pode_propor = [u for u, p in equipe.items() if p & {"comprador"}] if spec["comprador_propoe_conta"] else []
    pode_liberar = [u for u, p in equipe.items() if p & {"financeiro", "administrador", "diretor"}]
    pode_fin = [u for u, p in equipe.items() if p & {"financeiro", "administrador"}]
    aberto = e.status in ("previsto", "a_liberar", "liberado", "cambio_fechado")
    # incluir ou alterar conta
    for u in pode_conta + pode_propor:
        if e.conta == 0:
            out.append((f"{u} cadastra a conta", e._replace(conta=1, verificada=False, criou=u, alterou=u)))
        elif aberto and e.conta < 2:
            criou = u if spec["alteracao_cria_linha"] else e.criou
            st = e.status
            if st in ("liberado", "cambio_fechado") and spec["alteracao_trava_liberado"]:
                st = "a_liberar"
            out.append((f"{u} altera a conta", e._replace(conta=e.conta + 1, verificada=False, criou=criou, alterou=u, status=st,
                                                            aprov=frozenset() if st == "a_liberar" else e.aprov)))
    # verificar
    if e.conta and not e.verificada:
        for u in pode_conta:
            proibidos = {e.criou} | ({e.alterou} if spec["verifica_diferente_de_quem_alterou"] else set())
            if u not in proibidos:
                mesma = (u == e.alterou)
                out.append((f"{u} verifica a conta", e._replace(verificada=True, fez_conta_e_verificou=e.fez_conta_e_verificou or mesma)))
    if e.status == "previsto":
        out.append(("condição cumprida e pedido de liberação", e._replace(status="a_liberar", cond=True)))
    if e.status == "a_liberar" and e.verificada and e.cond:
        for u in pode_liberar:
            if u in e.aprov:
                continue
            ap = e.aprov | {u}
            if not acima_alcada or not spec["alcada_guarda_dois"]:
                # sem lugar para guardar o segundo aprovador, a função só enxerga quem chamou
                sozinho = acima_alcada and len(ap) < 2
                out.append((f"{u} libera", e._replace(status="liberado", aprov=ap, liberou_sozinho=e.liberou_sozinho or sozinho)))
            else:
                tem_diretor = any("diretor" in equipe[x] for x in ap)
                if len(ap) >= 2 and tem_diretor:
                    out.append((f"{u} dá a segunda aprovação", e._replace(status="liberado", aprov=ap)))
                else:
                    out.append((f"{u} dá a primeira aprovação", e._replace(aprov=ap)))
    if e.status == "liberado":
        for u in pode_fin:
            out.append((f"{u} fecha o câmbio", e._replace(status="cambio_fechado")))
    if e.status == "cambio_fechado":
        for u in pode_fin:
            if spec["envio_confere_conta"] and not e.verificada:
                continue
            out.append((f"{u} envia", e._replace(status="enviado", enviou_sem_verificar=e.enviou_sem_verificar or not e.verificada)))
    return out


def explorar(equipe, spec, acima_alcada):
    ini = Estado(0, False, None, None, "previsto", False, frozenset(), False, False, False)
    vistos = {ini: None}
    fila = collections.deque([ini])
    while fila:
        e = fila.popleft()
        for desc, n in acoes(e, equipe, spec, acima_alcada):
            if n not in vistos:
                vistos[n] = (e, desc)
                fila.append(n)
    return vistos


def caminho(vistos, e):
    passos = []
    while vistos[e]:
        e, d = vistos[e]
        passos.append(d)
    return " → ".join(reversed(passos))


def rodar(spec):
    s = Sim("S04", "Pagamento ao exterior e troca de conta bancária",
            ["Seis composições de equipe, com e sem valor acima da alçada.",
             "Leituras percorridas quando o contrato não fecha a regra: alteração de conta cria linha nova ou altera a existente; "
             "a trava de pagamentos pendentes alcança ou não o pagamento já liberado."])
    leituras = []
    chaves_abertas = [c for c in ("alteracao_cria_linha", "alteracao_trava_liberado") if spec[c] is None]
    for combo in itertools.product([False, True], repeat=len(chaves_abertas)):
        sp = dict(spec)
        sp.update(dict(zip(chaves_abertas, combo)))
        leituras.append(sp)
    total_estados = 0
    for nome, equipe in EQUIPES.items():
        aprovadores = [u for u, p in equipe.items() if p & {"financeiro", "administrador", "diretor"}]
        for acima_pedida in (False, True):
            for sp in leituras:
                # com a regra definida, a tela de configuração recusa ligar a alçada sem duas pessoas habilitadas
                acima = acima_pedida and not (sp.get("alcada_so_com_dois") and len(aprovadores) < 2)
                s.cenarios += 1
                v = explorar(equipe, sp, acima)
                total_estados += len(v)
                s.verificacoes += len(v)
                ruim = [e for e in v if e.enviou_sem_verificar]
                if ruim:
                    s.achado("P01", "bloqueio", "Dinheiro enviado para conta não verificada: a conta mudou depois da liberação e o envio seguiu",
                             f"equipe '{nome}': {caminho(v, ruim[0])}", "dados_11 (registrar_alteracao_dado_bancario, liberar_pagamento)",
                             "a alteração de conta devolve para 'a liberar' todo pagamento ainda não enviado, e o envio confere a conta de novo")
                duplo = [e for e in v if e.fez_conta_e_verificou and e.status == "enviado"]
                if duplo and len([u for u, p in equipe.items() if p & {"financeiro", "administrador"}]) > 1:
                    s.achado("P02", "bloqueio", "A mesma pessoa altera a conta e verifica a própria alteração",
                             f"equipe '{nome}': {caminho(v, duplo[0])}", "permissoes.md (G08), dados_05 (fornecedor_dado_bancario)",
                             "quem verifica tem de ser diferente de quem incluiu e de quem fez a última alteração")
                soz = [e for e in v if e.liberou_sozinho and e.status == "enviado"]
                if soz and acima:
                    s.achado("P03", "alta", "Pagamento acima da alçada sai com uma aprovação só: não há onde guardar o segundo aprovador",
                             f"equipe '{nome}': {caminho(v, soz[0])}", "dados_09 (pagamento_exterior), dados_11 (liberar_pagamento)",
                             "colunas do segundo aprovador e situação 'aguardando segunda aprovação'")
                ok = [e for e in v if e.status == "enviado" and e.verificada and not e.enviou_sem_verificar
                      and not e.fez_conta_e_verificou and not e.liberou_sozinho]
                if not ok:
                    grav = "alta" if len(equipe) > 1 else "media"
                    s.achado("P04", grav, "Equipe que não consegue pagar: nenhuma sequência permitida chega ao envio com as travas atendidas",
                             f"equipe '{nome}'" + (", valor acima da alçada" if acima else ""), "permissoes.md (G08), 05_MANUAL",
                             "deixar o comprador propor a conta (sem ler de volta) e o financeiro verificar; documentar o mínimo de duas pessoas")
    s.medida("estados percorridos", total_estados)
    s.medida("leituras do contrato percorridas", len(leituras))
    return s
