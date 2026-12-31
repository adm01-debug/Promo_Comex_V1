#!/usr/bin/env python3
"""Confere a coerência do plano: roteiro, contrato e etapas.

Uso: python3 plano/ferramentas/validar_plano.py [--gerar-fks] [--gerar-checklist] [--gerar-dicionario]
Sai com código 1 se achar qualquer problema.
"""
import pathlib
import re
import sys

RAIZ = pathlib.Path(__file__).resolve().parents[1]
CONTRATO = RAIZ / "contrato"
problemas = []
avisos = []


def ler(p):
    return p.read_text(encoding="utf-8")


# ---------- contrato ----------
itens = {"tabela": {}, "visao": {}, "funcao": {}, "borda": {}, "tela": {}, "dominio": {}}
colunas = {}  # tabela -> lista de linhas de coluna
for arq in sorted(CONTRATO.glob("*.md")):
    txt = ler(arq)
    blocos = re.split(r"^### ", txt, flags=re.M)
    for b in blocos[1:]:
        cab, _, corpo = b.partition("\n")
        m = re.match(r"(tabela|visao|funcao|borda|tela|dominio): (.+)$", cab.strip())
        if not m:
            continue
        tipo, nome = m.group(1), m.group(2).strip()
        if tipo == "funcao":
            nome = nome.split("(")[0].strip()
        if nome in itens[tipo]:
            problemas.append(f"contrato: {tipo} `{nome}` definido duas vezes ({itens[tipo][nome]} e {arq.name})")
        itens[tipo][nome] = arq.name
        if tipo == "tabela":
            mm = re.search(r"```\n(.*?)```", corpo, flags=re.S)
            colunas[nome] = mm.group(1).splitlines() if mm else []

# FKs e domínios citados nas colunas
fks = []  # (tabela, coluna, alvo)
for tab, linhas in colunas.items():
    for ln in linhas:
        nome_col = ln.split()[0] if ln.split() else ""
        for alvo in re.findall(r"FK→([a-z_0-9]+)", ln):
            fks.append((tab, nome_col, alvo))
            if alvo not in itens["tabela"]:
                problemas.append(f"contrato: `{tab}.{nome_col}` aponta para tabela inexistente `{alvo}`")
        for dom in re.findall(r"dom\(([a-z_0-9]+)\)", ln):
            if dom not in itens["dominio"]:
                problemas.append(f"contrato: `{tab}.{nome_col}` usa domínio inexistente `{dom}`")

# ---------- roteiro ----------
etapas = {}  # id -> dict
ordem = []
for arq in sorted(RAIZ.glob("ROTEIRO_parte*.md")):
    for ln in ler(arq).splitlines():
        m = re.match(r"^(E\d{3}) \| (F\d{2}[A-Z]?) \| ([a-z]+) \| (.+?) \|(.*)$", ln)
        if not m:
            continue
        eid, fase, tipo, titulo, refs = m.groups()
        if eid in etapas:
            problemas.append(f"roteiro: {eid} repetida")
        refs = [r.strip() for r in refs.split(",") if r.strip()]
        etapas[eid] = {"fase": fase, "tipo": tipo, "titulo": titulo.strip(), "refs": refs}
        ordem.append(eid)

esperadas = [f"E{n:03d}" for n in range(1, 508)]
if ordem != esperadas:
    faltam = [e for e in esperadas if e not in etapas]
    problemas.append(f"roteiro: numeração fora de ordem ou incompleta; faltam {faltam[:10]}; total {len(ordem)}")

criada_em = {}  # (tipo, nome) -> etapa
for eid in ordem:
    for r in etapas[eid]["refs"]:
        tipo, _, nome = r.partition(":")
        if tipo == "doc":
            continue
        if tipo not in itens:
            problemas.append(f"roteiro: {eid} cita tipo desconhecido `{r}`")
            continue
        if nome not in itens[tipo]:
            problemas.append(f"roteiro: {eid} cita `{r}`, que não existe no contrato")
        criada_em.setdefault((tipo, nome), eid)

for tipo in ("tabela", "visao", "funcao", "borda", "tela"):
    for nome, arq in itens[tipo].items():
        if (tipo, nome) not in criada_em:
            problemas.append(f"cobertura: {tipo} `{nome}` ({arq}) não aparece em nenhuma etapa do roteiro")

# ---------- chaves tardias ----------
tardias = []
for tab, col, alvo in fks:
    a, b = criada_em.get(("tabela", tab)), criada_em.get(("tabela", alvo))
    if a and b and alvo != tab and int(b[1:]) > int(a[1:]):
        tardias.append((tab, col, alvo, a, b))

if "--gerar-fks" in sys.argv:
    linhas = [
        "# Chaves estrangeiras tardias",
        "",
        "Gerado por `plano/ferramentas/validar_plano.py --gerar-fks`. Não editar à mão.",
        "",
        "Cada linha é uma coluna que aponta para uma tabela criada em etapa posterior. A coluna nasce sem a restrição, na etapa da tabela de origem; a restrição é criada na etapa E167, nesta ordem.",
        "",
        "| Tabela | Coluna | Aponta para | Tabela criada em | Alvo criado em |",
        "| --- | --- | --- | --- | --- |",
    ]
    for t in sorted(tardias):
        linhas.append(f"| `{t[0]}` | `{t[1]}` | `{t[2]}` | {t[3]} | {t[4]} |")
    linhas.append("")
    linhas.append(f"Total: {len(tardias)} restrições.")
    (CONTRATO / "fks_tardias.md").write_text("\n".join(linhas) + "\n", encoding="utf-8")

# ---------- etapas completas ----------
SECOES = ["**O que fazer**", "**Detalhes que não podem faltar**", "**Pronto quando**", "**Como verificar**", "**Não fazer**"]
vistas = {}
dir_etapas = RAIZ / "etapas"
arquivos = sorted(dir_etapas.glob("F*.md")) if dir_etapas.exists() else []
for arq in arquivos:
    txt = ler(arq)
    partes = re.split(r"^### (E\d{3}) — ", txt, flags=re.M)
    for i in range(1, len(partes), 2):
        eid, corpo = partes[i], partes[i + 1]
        titulo = corpo.split("\n", 1)[0].strip()
        if eid in vistas:
            problemas.append(f"etapas: {eid} aparece em {vistas[eid]} e em {arq.name}")
        vistas[eid] = arq.name
        if eid not in etapas:
            problemas.append(f"etapas: {eid} em {arq.name} não existe no roteiro")
            continue
        if titulo != etapas[eid]["titulo"]:
            problemas.append(f"etapas: título de {eid} difere do roteiro ({arq.name})")
        if not arq.name.startswith(etapas[eid]["fase"]):
            problemas.append(f"etapas: {eid} está em {arq.name}, mas é da fase {etapas[eid]['fase']}")
        for s in SECOES:
            if s not in corpo:
                problemas.append(f"etapas: {eid} sem a seção {s}")
        if "- [ ]" not in corpo:
            problemas.append(f"etapas: {eid} sem caixas em Pronto quando")
        m = re.search(r"\*\*Depende de:\*\* (.+)", corpo)
        if not m:
            problemas.append(f"etapas: {eid} sem a linha Depende de")
        else:
            for dep in re.findall(r"E\d{3}", m.group(1)):
                if dep not in etapas:
                    problemas.append(f"etapas: {eid} depende de {dep}, que não existe")
                elif int(dep[1:]) >= int(eid[1:]):
                    problemas.append(f"etapas: {eid} depende de {dep}, que vem depois")
        palavras = len(corpo.split())
        if palavras < 90:
            avisos.append(f"etapas: {eid} curta demais ({palavras} palavras)")
        if re.search(r"ldi_[A-Za-z0-9]{6,}|sk-[A-Za-z0-9]{20,}|eyJ[A-Za-z0-9_-]{20,}", corpo):
            problemas.append(f"etapas: {eid} parece conter segredo")
if arquivos:
    faltando = [e for e in esperadas if e not in vistas]
    if faltando:
        problemas.append(f"etapas: faltam {len(faltando)} etapas completas, por exemplo {faltando[:8]}")

if "--gerar-checklist" in sys.argv:
    linhas = ["# Lista de verificação das 507 etapas", "", "Marque a caixa na mesma PR que conclui a etapa. Gerado de `ROTEIRO_parte1.md` e `ROTEIRO_parte2.md`.", ""]
    fase_atual = None
    for eid in ordem:
        e = etapas[eid]
        if e["fase"] != fase_atual:
            fase_atual = e["fase"]
            linhas += ["", f"## {fase_atual}", ""]
        linhas.append(f"- [ ] **{eid}** {e['titulo']}")
    (RAIZ / "CHECKLIST.md").write_text("\n".join(linhas) + "\n", encoding="utf-8")

# ---------- dicion?rio de dados ----------
if "--gerar-dicionario" in sys.argv:
    def analisar(ln):
        """Devolve (coluna, tipo, nulo, resto) de uma linha de coluna do contrato."""
        partes = ln.split(None, 2)
        if len(partes) < 2:
            return None
        col, tipo = partes[0], partes[1]
        resto = partes[2] if len(partes) > 2 else ""
        nulo = "" if "NN" in resto.split() else "sim"
        return col, tipo, nulo, resto

    linhas = [
        "# Dicion?rio de dados",
        "",
        "Gerado por `plano/ferramentas/validar_plano.py --gerar-dicionario`. N?o editar ? m?o.",
        "",
        "Cada se??o ? uma tabela do contrato, com a etapa que a cria, as colunas, o tipo, se aceita nulo, "
        "o dom?nio (quando declarado por `dom(...)`), a chave estrangeira (quando `FK?` ou `FK!`) e as "
        "restri??es de linha (`UQ`, `IDX`, `CK`, `DF`). `FK?` ? chave tardia: a restri??o nasce na E167.",
        "",
        "| Tabelas | Vis?es | Fun??es | Dom?nios | Telas |",
        "| --- | --- | --- | --- | --- |",
        f"| {len(itens['tabela'])} | {len(itens['visao'])} | {len(itens['funcao'])} | "
        f"{len(itens['dominio'])} | {len(itens['tela'])} |",
        "",
    ]

    for tab in sorted(itens["tabela"]):
        etapa = criada_em.get(("tabela", tab), "?")
        linhas += [f"## `{tab}`", "", f"- Arquivo: `{itens['tabela'][tab]}`",
                   f"- Criada em: {etapa}", ""]
        corpo = colunas.get(tab) or []
        # descri??o livre entre o cabe?alho e o bloco de c?digo
        if corpo:
            linhas += ["| Coluna | Tipo | Aceita nulo | Dom?nio | Chave estrangeira | Restri??o na coluna |",
                       "| --- | --- | --- | --- | --- | --- |"]
        n = 0
        for ln in corpo:
            a = analisar(ln)
            if not a:
                continue
            col, tipo, nulo, resto = a
            dom = ", ".join(re.findall(r"dom\(([a-z_0-9]+)\)", resto)) or ""
            fk = ", ".join(re.findall(r"FK[?!]([a-z_0-9]+)", resto)) or ""
            if fk:
                alvo_etapa = criada_em.get(("tabela", fk), "?")
                fk = f"`{fk}` ({alvo_etapa})"
            marcas = " ".join(re.findall(r"\b(?:CK|DF)=[^ ]+", resto))
            linhas.append(f"| `{col}` | `{tipo}` | {nulo or 'n?o'} | {dom} | {fk} | {marcas} |")
            n += 1
        if not n:
            linhas.append("_Tabela sem colunas declaradas no contrato._")
        # restri??es de linha
        regras = [ln.strip() for ln in corpo if re.match(r"^(UQ|IDX|CK)\b", ln.strip())]
        if regras:
            linhas += ["", "**Restri??es de linha**", ""]
            linhas += [f"- `{r}`" for r in regras]
        linhas.append("")

    linhas += ["", f"Total: {len(itens['tabela'])} tabelas, "
                   f"{sum(len(colunas.get(t) or []) for t in colunas)} linhas de coluna no contrato."]
    (CONTRATO / "dicionario_de_dados.md").write_text("\n".join(linhas) + "\n", encoding="utf-8")

# ---------- resultado ----------
print(f"contrato: {len(itens['tabela'])} tabelas, {len(itens['dominio'])} domínios, {len(itens['visao'])} visões, "
      f"{len(itens['funcao'])} funções, {len(itens['borda'])} funções de borda, {len(itens['tela'])} telas")
print(f"roteiro: {len(ordem)} etapas; chaves tardias: {len(tardias)}; etapas completas: {len(vistas)}")
for a in avisos:
    print("AVISO", a)
for p in problemas:
    print("PROBLEMA", p)
print("OK" if not problemas else f"{len(problemas)} problema(s)")
sys.exit(1 if problemas else 0)
