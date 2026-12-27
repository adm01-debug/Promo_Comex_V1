"""Estrutura comum dos simuladores: contagem de cenários e registro de achados."""
import collections

GRAVIDADES = ["bloqueio", "alta", "media", "baixa", "melhoria"]


class Sim:
    """Um simulador. Conta cenários e verificações e junta achados por código."""

    def __init__(self, codigo, nome, premissas=None):
        self.codigo = codigo
        self.nome = nome
        self.premissas = premissas or []
        self.cenarios = 0
        self.verificacoes = 0
        self.achados = collections.OrderedDict()
        self.medidas = collections.OrderedDict()

    def achado(self, codigo, gravidade, titulo, exemplo=None, onde=None, correcao=None):
        """Registra uma ocorrência de um achado. O mesmo código soma ocorrências."""
        assert gravidade in GRAVIDADES, gravidade
        a = self.achados.setdefault(codigo, {"codigo": codigo, "gravidade": gravidade, "titulo": titulo,
                                             "ocorrencias": 0, "exemplos": [], "casos": [], "onde": onde, "correcao": correcao})
        a["ocorrencias"] += 1
        if exemplo and exemplo not in a["casos"] and len(a["casos"]) < 120:
            a["casos"].append(exemplo)          # todos os casos distintos, para corrigir um a um
            if len(a["exemplos"]) < 3:
                a["exemplos"].append(exemplo)
        return a

    def medida(self, nome, valor):
        self.medidas[nome] = valor

    def resultado(self):
        return {"codigo": self.codigo, "nome": self.nome, "premissas": self.premissas,
                "cenarios": self.cenarios, "verificacoes": self.verificacoes,
                "medidas": dict(self.medidas), "achados": list(self.achados.values())}
