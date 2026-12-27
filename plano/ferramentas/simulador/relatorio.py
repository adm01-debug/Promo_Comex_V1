#!/usr/bin/env python3
"""Monta plano/simulacoes/RELATORIO.md a partir das rodadas gravadas por rodar.py.

Uso: python3 plano/ferramentas/simulador/relatorio.py
Lê rodada_1.json (contrato antes das correções) e a rodada de maior número (contrato atual).
"""
import json
import pathlib

RAIZ = pathlib.Path(__file__).resolve().parents[2]
SAIDA = RAIZ / "simulacoes"
ORDEM = {"bloqueio": 0, "alta": 1, "media": 2, "baixa": 3, "melhoria": 4}
NOME_G = {"bloqueio": "bloqueio", "alta": "alta", "media": "média", "baixa": "baixa", "melhoria": "melhoria"}


def milhar(n):
    return f"{n:,}".replace(",", ".")


def main():
    rodadas = sorted(SAIDA.glob("rodada_*.json"), key=lambda p: int(p.stem.split("_")[1]))
    r1 = json.loads(rodadas[0].read_text(encoding="utf-8"))
    rf = json.loads(rodadas[-1].read_text(encoding="utf-8"))
    aceitos = json.loads((SAIDA / "aceitos.json").read_text(encoding="utf-8")) if (SAIDA / "aceitos.json").exists() else {}
    correcoes = json.loads((SAIDA / "correcoes.json").read_text(encoding="utf-8")) if (SAIDA / "correcoes.json").exists() else {}
    finais = {a["codigo"]: a for s in rf["simuladores"] for a in s["achados"]}
    L = []
    w = L.append
    w("# Simulações de cenários do dia a dia — relatório\n")
    w("Antes de o plano ir para o repositório, o contrato (banco, funções, telas, integrações), o manual e o motor de custo passaram por uma bateria de simulações. "
      "Cada simulador monta situações do dia a dia de uma importadora, aplica as regras como estão escritas no plano e procura falha, lacuna e regra com duas leituras. "
      "O que apareceu foi corrigido no plano, e a bateria rodou de novo.\n")
    w("O sistema ainda não existe: o que se simula aqui é o projeto dele. Cada simulador lê as regras direto dos arquivos do plano, então muda junto com o plano. "
      "As frequências usadas para sortear os cenários são premissas, escritas em cada seção; servem para achar as situações, não para medir o mercado.\n")
    w("## Resultado\n")
    tot1 = sum(len(s["achados"]) for s in r1["simuladores"])
    g1 = {}
    for s in r1["simuladores"]:
        for a in s["achados"]:
            g1[a["gravidade"]] = g1.get(a["gravidade"], 0) + 1
    abertos = [a for a in finais.values() if not a.get("aceito")]
    w("| | Rodada 1: plano como estava | Rodada {}: plano corrigido |".format(rf["rodada"]))
    w("| --- | --- | --- |")
    w(f"| Cenários rodados | {milhar(r1['cenarios'])} | {milhar(rf['cenarios'])} |")
    w(f"| Verificações feitas | {milhar(r1['verificacoes'])} | {milhar(rf['verificacoes'])} |")
    w(f"| Regras que o contrato definia, das {len(rf['chaves'])} que as simulações cobraram | {sum(1 for v in r1['chaves'].values() if v)} | {sum(1 for v in rf['chaves'].values() if v)} |")
    w(f"| Achados | {tot1} ({g1.get('bloqueio',0)} de bloqueio, {g1.get('alta',0)} de gravidade alta, {g1.get('media',0)} média, {g1.get('baixa',0)} baixa) | "
      f"{len(finais)} ({len(abertos)} em aberto, {len(finais)-len(abertos)} aceitos com justificativa) |\n")
    w("## Os simuladores\n")
    w("| Código | Simulador | Cenários | Verificações | Achados na rodada 1 | Em aberto no fim |")
    w("| --- | --- | --- | --- | --- | --- |")
    por_cod_f = {s["codigo"]: s for s in rf["simuladores"]}
    for s in r1["simuladores"]:
        sf = por_cod_f.get(s["codigo"], {"achados": []})
        ab = sum(1 for a in sf["achados"] if not a.get("aceito"))
        w(f"| {s['codigo']} | {s['nome']} | {milhar(s['cenarios'])} | {milhar(s['verificacoes'])} | {len(s['achados'])} | {ab} |")
    w("")
    w("Para rodar de novo: `python3 plano/ferramentas/simulador/rodar.py --rodada N` e depois `python3 plano/ferramentas/simulador/relatorio.py`. "
      "O executor roda a bateria sempre que mexer no contrato: achado de bloqueio ou de gravidade alta em aberto faz o comando sair com erro.\n")
    w("## Achados, por simulador\n")
    for s in r1["simuladores"]:
        w(f"### {s['codigo']} — {s['nome']}\n")
        if s["premissas"]:
            w("Premissas:")
            for p in s["premissas"]:
                w(f"- {p}")
            w("")
        sf = por_cod_f.get(s["codigo"])
        if s["medidas"]:
            w("| Medida | Rodada 1 | Rodada final |")
            w("| --- | --- | --- |")
            for k, v in s["medidas"].items():
                vf = sf["medidas"].get(k, "") if sf else ""
                w(f"| {k} | {v} | {vf} |")
            w("")
        if not s["achados"]:
            w("Nenhum achado.\n")
            continue
        w("| Código | Gravidade | Ocorrências | Achado | Exemplo | Correção aplicada no plano | Situação |")
        w("| --- | --- | --- | --- | --- | --- | --- |")
        for a in sorted(s["achados"], key=lambda x: (ORDEM[x["gravidade"]], x["codigo"])):
            f = finais.get(a["codigo"])
            if f is None:
                sit = "corrigido"
            elif f.get("aceito"):
                sit = "aceito: " + aceitos.get(a["codigo"], "")
            else:
                sit = "em aberto"
            ex = (a["exemplos"][0] if a["exemplos"] else "").replace("|", "/")
            cor = correcoes.get(a["codigo"], a.get("correcao") or "").replace("|", "/")
            w(f"| {a['codigo']} | {NOME_G[a['gravidade']]} | {milhar(a['ocorrencias'])} | {a['titulo'].replace('|', '/')} | {ex} | {cor} | {sit} |")
        w("")
    novos = [a for c, a in finais.items() if c not in {x["codigo"] for s in r1["simuladores"] for x in s["achados"]}]
    if novos:
        w("### Achados que só apareceram depois das correções\n")
        for a in novos:
            sit = "aceito: " + aceitos.get(a["codigo"], "") if a.get("aceito") else "em aberto"
            w(f"- {a['codigo']} ({NOME_G[a['gravidade']]}): {a['titulo']}. {sit}")
        w("")
    w("## O que a simulação não cobre\n")
    w("- O código, que ainda não foi escrito. Os testes de cada etapa cobrem o código; os cenários deste relatório viram casos de teste nas etapas E457 a E470.")
    w("- A resposta real das fontes externas (Logcomex, 52wmb, Portal Único, agregador de rastreio). Cada conector tem a sua chamada de conferência na própria etapa.")
    w("- A regra fiscal em si. O motor confere a conta contra os casos de referência; a alíquota e a base legal vêm da pesquisa e são conferidas pelo contador antes do primeiro uso.")
    w("- Desempenho com muito dado e comportamento de tela (toque, leitor de tela, tela estreita). São cobertos pelas etapas de teste e de acessibilidade.")
    (SAIDA / "RELATORIO.md").write_text("\n".join(L) + "\n", encoding="utf-8")
    print("gravado", SAIDA / "RELATORIO.md", len(L), "linhas")


if __name__ == "__main__":
    main()
