#!/usr/bin/env python3
"""Roda todas as simulações de cenários do dia a dia contra o plano.

Uso: python3 plano/ferramentas/simulador/rodar.py --rodada N [--rapido]
A rodada 1 é a linha de base publicada: não a refaça.

Lê o contrato e o manual, descobre quais regras o contrato já define (as "chaves" abaixo) e roda
os onze simuladores. Grava plano/simulacoes/rodada_N.json. Sai com código 1 se sobrar achado de
gravidade "bloqueio" ou "alta" que não esteja em plano/simulacoes/aceitos.json.
"""
import json
import pathlib
import sys
import time

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import contrato as C  # noqa: E402
import sim_acesso, sim_cobertura, sim_custo, sim_pagamento, sim_processo  # noqa: E402
import sim_rastreio, sim_radar, sim_inteligencia, sim_pedido, sim_prazos, sim_eventos  # noqa: E402

SAIDA = C.RAIZ / "simulacoes"


def chaves_do_contrato(k, m):
    """Cada chave diz se o contrato já fecha uma regra. Tudo sai do texto do contrato e do manual."""
    corpo = lambda tipo, nome: k.corpo.get((tipo, nome), "").lower()
    motor = C.ler(C.CONTRATO / "motor_de_custo.md").lower()
    alt = corpo("funcao", "registrar_alteracao_dado_bancario")
    radar = corpo("funcao", "radar_saldo") + corpo("tabela", "radar_movimento")
    planej = " ".join(t["corpo"].lower() for r, t in k.telas.items() if "prazo" in r or "planejador" in r)
    linha_radar = next((l for l in m.texto.splitlines() if l.startswith("| Habilitação (Radar)")), "").lower()
    hash_ln = k.colunas.get("embarque_registro", {}).get("hash_dedup", "").lower()
    return {
        # pagamento
        "comprador_propoe_conta": k.tem("funcao", "propor_dado_bancario"),
        "alteracao_cria_linha": True if "linha nova" in alt else None,
        "alteracao_trava_liberado": True if "ainda não enviado" in alt else None,
        "verifica_diferente_de_quem_alterou": "alterou" in corpo("funcao", "verificar_dado_bancario"),
        "alcada_guarda_dois": k.coluna("pagamento_exterior", "segundo_aprovador_id"),
        "envio_confere_conta": k.tem("funcao", "registrar_envio_pagamento"),
        "alcada_so_com_dois": "duas pessoas" in corpo("funcao", "liberar_pagamento"),
        # processo
        "avanco_por_evento": k.tem("funcao", "avancar_processo_por_evento"),
        "rolagem_manual": "digitad" in m.alertas.get("CARGA_ROLADA", {}).get("quando", "").lower(),
        "eta_base_definida": k.coluna("embarque", "eta_avisada"),
        "f_pausar": k.tem("funcao", "pausar_processo") and k.tem("funcao", "retomar_processo"),
        "f_cancelar": k.tem("funcao", "cancelar_processo"),
        "etapa_inicial": "etapa_inicial_codigo" in corpo("funcao", "criar_processo"),
        "saldo_por_embarque": k.tem("funcao", "recalcular_saldo_pedido"),
        "checklist_idempotente": "nunca duplica" in corpo("funcao", "instanciar_checklist_etapa"),
        "conta_de_parceiro": k.coluna("fornecedor_dado_bancario", "parceiro_id"),
        # rastreio
        "marco_qual_evento_vale": "prioridade" in corpo("funcao", "registrar_evento_rastreio") + corpo("funcao", "registrar_marco"),
        "free_time_dia_base": k.coluna("embarque", "free_time_conta_dia_base"),
        "data_local_do_fato": "data local do lugar do fato" in C.ler(C.CONTRATO / "dados_00_convencoes.md").lower(),
        # radar
        "radar_base_valor_aduaneiro": "valor aduaneiro" in radar,
        "radar_encomenda_conta": "limite do encomendante" in linha_radar,
        "radar_janela_definida": "seis meses de calendário" in radar,
        "radar_amostra_fora": k.coluna("processo_importacao", "cobertura_cambial"),
        "radar_por_matriz": "matriz" in corpo("funcao", "radar_saldo"),
        "radar_data_registro": "radar" in corpo("funcao", "recalcular_previsoes_processo"),
        # inteligência
        "normalizacao_ampliada": "import and export" in corpo("funcao", "normalizar_nome_empresa"),
        "dedup_com_fonte": "fonte" in hash_ln,
        "contagem_entre_fontes": k.coluna("relacao_comercial", "fonte_principal_id"),
        "dedup_id_externo": "id_externo" in hash_ln or "(fonte_id, id_externo)" in corpo("tabela", "embarque_registro"),
        # pedido
        "saldo_pela_invoice": k.tem("funcao", "recalcular_saldo_pedido"),
        "alocacao_com_trava": "trava a linha" in corpo("funcao", "alocar_item_pedido"),
        "mover_confere_origem": "de_etapa_id" in corpo("funcao", "mover_processo_etapa"),
        "pular_etapas_definido": "próxima etapa" in corpo("funcao", "mover_processo_etapa"),
        # prazos
        "planejador_desconta_parada": "parada de fábrica" in planej or "fábrica parada" in planej,
        # motor de custo
        "motor_preco_inclui_frete": "preco_inclui_frete" in motor,
        "motor_taxas_cambio": "taxas_cambio" in motor,
        "motor_residuo": "resíduo" in motor,
        "motor_reserva_rateio": "ordem de reserva" in motor,
        "motor_peso_liquido": "peso líquido obrigatório" in motor,
        "motor_quantidade_zero": "quantidade zero" in motor,
    }


def main():
    if "--rodada" not in sys.argv or "--help" in sys.argv:
        sys.exit(__doc__)
    rodada = int(sys.argv[sys.argv.index("--rodada") + 1])
    rapido = "--rapido" in sys.argv
    k, m = C.Contrato(), C.Manual()
    riscos = C.riscos_da_pesquisa()
    ch = chaves_do_contrato(k, m)
    f = 0.1 if rapido else 1
    t0 = time.time()
    sims = [
        sim_acesso.rodar(k),
        sim_cobertura.rodar(k, m, riscos),
        sim_custo.rodar(ch, n=int(20000 * f)),
        sim_pagamento.rodar(ch),
        sim_processo.rodar(m, ch, n=int(10000 * f)),
        sim_rastreio.rodar(ch, n=int(6000 * f)),
        sim_radar.rodar(ch, n=int(4000 * f)),
        sim_inteligencia.rodar(ch, n=int(8000 * f)),
        sim_pedido.rodar(ch, n=int(8000 * f)),
        sim_prazos.rodar(k, ch, n=int(5000 * f)),
        sim_eventos.rodar(n=int(6000 * f)),
    ]
    res = [s.resultado() for s in sims]
    aceitos = {}
    arq_ac = SAIDA / "aceitos.json"
    if arq_ac.exists():
        aceitos = json.loads(arq_ac.read_text(encoding="utf-8"))
    tot_c = sum(r["cenarios"] for r in res)
    tot_v = sum(r["verificacoes"] for r in res)
    abertos = []
    print(f"rodada {rodada}: {tot_c} cenários, {tot_v} verificações, {time.time()-t0:.0f}s")
    print(f"regras que o contrato já define: {sum(1 for v in ch.values() if v)} de {len(ch)}")
    for r in res:
        graves = [a for a in r["achados"] if a["gravidade"] in ("bloqueio", "alta")]
        print(f"  {r['codigo']} {r['nome']}: {r['cenarios']} cenários, {r['verificacoes']} verificações, "
              f"{len(r['achados'])} achados ({len(graves)} de bloqueio ou alta)")
        for a in r["achados"]:
            a["aceito"] = aceitos.get(a["codigo"])
            marca = " [aceito]" if a["aceito"] else ""
            print(f"      {a['codigo']} {a['gravidade']:8} x{a['ocorrencias']:<6} {a['titulo'][:95]}{marca}")
            if a["gravidade"] in ("bloqueio", "alta") and not a["aceito"]:
                abertos.append(a["codigo"])
    SAIDA.mkdir(exist_ok=True)
    (SAIDA / f"rodada_{rodada}.json").write_text(json.dumps(
        {"rodada": rodada, "cenarios": tot_c, "verificacoes": tot_v, "chaves": ch, "simuladores": res},
        ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"achados de bloqueio ou alta em aberto: {len(abertos)}")
    sys.exit(1 if abertos else 0)


if __name__ == "__main__":
    main()
