"""Lê o contrato do plano (plano/contrato/*.md) e o manual para os simuladores.

Nada aqui é digitado à mão: tabelas, colunas, domínios, telas, grupos de permissão,
etapas do Kanban e regras de alerta saem dos arquivos do plano. Assim, quando o
contrato muda, a simulação muda junto.
"""
import pathlib
import re

RAIZ = pathlib.Path(__file__).resolve().parents[2]  # plano/
CONTRATO = RAIZ / "contrato"
REPO = RAIZ.parent

PAPEIS = ["administrador", "diretor", "coordenador", "comprador", "financeiro", "assistente", "leitor"]


def ler(p):
    return pathlib.Path(p).read_text(encoding="utf-8")


class Contrato:
    def __init__(self):
        self.itens = {k: {} for k in ("tabela", "visao", "funcao", "borda", "tela", "dominio")}
        self.corpo = {}       # (tipo, nome) -> texto do bloco
        self.colunas = {}     # tabela -> {coluna: linha}
        self.dominios = {}    # nome -> [valores]
        self.texto_total = ""
        for arq in sorted(CONTRATO.glob("*.md")):
            txt = ler(arq)
            self.texto_total += "\n" + txt
            for b in re.split(r"^### ", txt, flags=re.M)[1:]:
                cab, _, corpo = b.partition("\n")
                m = re.match(r"(tabela|visao|funcao|borda|tela|dominio): (.+)$", cab.strip())
                if not m:
                    continue
                tipo, nome = m.group(1), m.group(2).strip()
                assinatura = nome
                if tipo == "funcao":
                    nome = nome.split("(")[0].strip()
                corpo = re.split(r"^## ", corpo, flags=re.M)[0]
                self.itens[tipo][nome] = arq.name
                self.corpo[(tipo, nome)] = assinatura + "\n" + corpo
                if tipo == "tabela":
                    mm = re.search(r"```\n(.*?)```", corpo, flags=re.S)
                    cols = {}
                    for ln in (mm.group(1).splitlines() if mm else []):
                        p = ln.split()
                        if p and re.match(r"^[a-z_0-9]+$", p[0]) and p[0] not in ("UQ", "IDX", "CK"):
                            cols[p[0]] = ln
                    self.colunas[nome] = cols
                if tipo == "dominio":
                    linha = next((l for l in corpo.splitlines() if l.strip()), "")
                    self.dominios[nome] = [v.strip() for v in linha.split("|") if v.strip()]
        self._permissoes()
        self._telas()

    # ---------- permissões ----------
    def _papeis_do_texto(self, t):
        t = t.lower()
        if "**infra**" in t or t.strip() in ("", "ninguém"):
            return set()
        m = re.search(r"todos menos ([a-z, e]+)", t)
        if m:
            fora = {p for p in PAPEIS if p in m.group(1)}
            return set(PAPEIS) - fora
        primeira = re.split(r"[;.]", t)[0]
        if "todos" in primeira:
            return set(PAPEIS)
        if "próprio usuário" in primeira:
            return set(PAPEIS)
        if "os mesmos" in primeira:
            return None  # resolvido por quem chama
        return {p for p in PAPEIS if p in primeira}

    def _permissoes(self):
        self.grupo_de = {}     # tabela -> grupo
        self.grupos = {}       # grupo -> dict(le, escreve, cancela, obs, texto_le)
        txt = ler(CONTRATO / "permissoes.md")
        for ln in txt.splitlines():
            m = re.match(r"^\| (G\d\d) [^|]*\|(.*)\|$", ln)
            if not m:
                continue
            g = m.group(1)
            cel = [c.strip() for c in m.group(2).split("|")]
            tabelas, le, escreve, cancela = cel[0], cel[1], cel[2], cel[3]
            obs = cel[4] if len(cel) > 4 else ""
            r_le = self._papeis_do_texto(le)
            r_es = self._papeis_do_texto(escreve)
            if r_es is None:
                r_es = set(r_le)
            r_ca = self._papeis_do_texto(cancela) or set()
            self.grupos[g] = {"le": r_le, "escreve": r_es, "cancela": r_ca, "obs": obs,
                              "texto_le": le, "texto_escreve": escreve}
            for t in re.findall(r"`([a-z_0-9]+)`", tabelas):
                self.grupo_de[t] = g
            if "todas de `dados_02_referencia.md`" in tabelas:
                for t, arq in self.itens["tabela"].items():
                    if arq == "dados_02_referencia.md" and t not in self.grupo_de:
                        self.grupo_de[t] = g
        # tabelas citadas em G02/G10 também são de dados_02: o grupo mais específico vence
        for ln in txt.splitlines():
            m = re.match(r"^\| (G\d\d) [^|]*\|([^|]*)\|", ln)
            if m and m.group(1) != "G01":
                for t in re.findall(r"`([a-z_0-9]+)`", m.group(2)):
                    self.grupo_de[t] = m.group(1)

    # ---------- telas ----------
    def _papeis_da_tela(self, t):
        t = t.lower()
        if "sem login" in t or "público" in t or "link válido" in t or "sem papel" in t:
            return None, "publico"
        base = t.split("(")[0]
        if "todos" in base or base.strip() == "":
            return set(PAPEIS), "todos"
        return {p for p in PAPEIS if p in base}, "lista"

    def _telas(self):
        self.telas = {}
        ultimo_com_papeis = {}
        for rota, arq in self.itens["tela"].items():
            corpo = self.corpo[("tela", rota)]
            m = re.search(r"Papéis: ([^\n]+)", corpo)
            if m:
                papeis, modo = self._papeis_da_tela(m.group(1))
            else:
                # aba sem linha de papéis herda da rota mãe
                mae = next((r for r in sorted(self.itens["tela"], key=len, reverse=True)
                            if rota.startswith(r + "/") and r in self.telas), None)
                papeis, modo = (self.telas[mae]["papeis"], "herdado") if mae else (set(PAPEIS), "todos")
            dados = ""
            md = re.search(r"^Dados: (.+)$", corpo, flags=re.M)
            if md:
                dados = md.group(1)
            refs = re.findall(r"`([a-zA-Z_0-9\-\.]+)(?:\([^`]*\))?`", dados)
            so = {}   # dado -> papéis que o carregam, quando a tela restringe com [só ...]
            for mq in re.finditer(r"`([a-zA-Z_0-9\-\.]+)(?:\([^`]*\))?` \[só ([^\]]+)\]", dados):
                so[mq.group(1)] = {p_ for p_ in PAPEIS if p_ in mq.group(2)}
            acoes = ""
            ma = re.search(r"^Ações[^:]*: (.+)$", corpo, flags=re.M)
            if ma:
                acoes = ma.group(1)
            self.telas[rota] = {"papeis": papeis, "modo": modo, "refs": refs, "dados": dados, "so": so,
                                "acoes": acoes, "corpo": corpo, "arquivo": arq}

    # ---------- utilidades ----------
    def tem(self, tipo, nome):
        return nome in self.itens[tipo]

    def coluna(self, tabela, coluna):
        return coluna in self.colunas.get(tabela, {})

    def cita(self, trecho):
        return trecho in self.texto_total


class Manual:
    """Etapas do Kanban, itens de verificação e regras de alerta, lidos do manual."""

    def __init__(self):
        txt = ler(RAIZ / "05_MANUAL_DA_IMPORTACAO.md")
        self.texto = txt
        self.etapas = []
        for b in re.split(r"^### Etapa ", txt, flags=re.M)[1:]:
            cab, _, corpo = b.partition("\n")
            m = re.match(r"(\d+) — `([a-z_]+)` · ([^·]+) · macrofase ([a-z]+) · prazo (.+)$", cab.strip())
            if not m:
                continue
            corpo = re.split(r"^## ", corpo, flags=re.M)[0]
            itens = []
            for ln in corpo.splitlines():
                mi = re.match(r"^- (\[obrigatório\] )?(.+)$", ln)
                if mi:
                    texto = mi.group(2)
                    marc = re.findall(r"\{([^}]+)\}", texto)
                    itens.append({"obrigatorio": bool(mi.group(1)), "texto": texto, "marcas": marc})
            prazo_txt = m.group(5).strip()
            mp = re.match(r"(\d+) dias", prazo_txt)
            fora = re.search(r"^Não se aplica ao modal: (.+)$", corpo, flags=re.M)
            self.etapas.append({"n": int(m.group(1)), "codigo": m.group(2), "nome": m.group(3).strip(),
                                "fora_dos_modais": [x.strip().strip("`.") for x in fora.group(1).split(",")] if fora else [],
                                "macrofase": m.group(4), "prazo": int(mp.group(1)) if mp else None,
                                "prazo_txt": prazo_txt, "itens": itens,
                                "marco_saida": (re.search(r"Marco de saída: `([a-z_]+)`", corpo) or [None, None])[1]})
        self.alertas = {}
        for ln in txt.splitlines():
            m = re.match(r"^\| `([A-Z_]+)` \| ([^|]+)\| ([^|]+)\| ([^|]+)\|$", ln)
            if m:
                self.alertas[m.group(1)] = {"quando": m.group(2).strip(), "padrao": m.group(3).strip(),
                                            "severidade": m.group(4).strip()}
        mm = re.search(r"^## 4\. Marcos\n\n(.+?)\n\n", txt, flags=re.S | re.M)
        self.marcos = re.findall(r"`([a-z_]+)`", mm.group(1)) if mm else []


def riscos_da_pesquisa():
    """Catálogo de riscos da pesquisa 06: (categoria, risco, controle)."""
    txt = ler(REPO / "pesquisa" / "06_riscos_conformidade_glossario.md")
    sec = re.search(r"^## 1\. Catálogo de riscos\n(.+?)^## 2\.", txt, flags=re.S | re.M)
    out, cat = [], ""
    for ln in (sec.group(1).splitlines() if sec else []):
        mc = re.match(r"^\| \*\*([A-Z])\. ([^*]+)\*\*", ln)
        if mc:
            cat = mc.group(2).strip()
            continue
        cel = [c.strip() for c in ln.strip().strip("|").split("|")]
        if len(cel) == 5 and cel[0] not in ("Risco", "---") and not cel[0].startswith("-"):
            out.append({"categoria": cat, "risco": cel[0], "como": cel[1], "sinal": cel[2],
                        "mitigar": cel[3], "controle": cel[4]})
    return out
