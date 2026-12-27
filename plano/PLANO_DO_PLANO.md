# O plano para criar o plano

Como estas 500 etapas foram feitas, na ordem.

1. Ler o histórico do estudo e o padrão técnico do ecossistema (molde `Promo_Supply_V2` e kit).
2. Pesquisar em nove frentes: Logcomex e 52wmb, sistemas brasileiros, plataformas de dados, plataformas globais, portos e estados, riscos e glossário, fontes gratuitas, ecossistema, tributos. Resultado em `pesquisa/`.
3. Tirar da pesquisa o que copiar de cada sistema (`01_ANALISE_DOS_SISTEMAS.md`).
4. Escrever o manual da importação, que carrega a experiência do setor (`05_MANUAL_DA_IMPORTACAO.md`).
5. Decidir arquitetura e separar o que é decisão do dono (`00_VISAO_E_ARQUITETURA.md`).
6. Escrever o contrato: banco, permissões, funções, telas, integrações e motor de custo (`contrato/`).
7. Dividir a construção em 30 fases e 500 etapas de uma linha (`ROTEIRO_parte1.md` e `ROTEIRO_parte2.md`).
8. Criar o programa que confere tudo contra tudo (`ferramentas/validar_plano.py`).
9. Escrever cada etapa por inteiro (`etapas/`).
10. Simular os cenários do dia a dia contra o contrato (`ferramentas/simulador/`, `simulacoes/RELATORIO.md`).
11. Corrigir contrato, manual, roteiro e etapas com o que a simulação e a escrita acharam; simular de novo.
12. Conferência final por programa: numeração, títulos, dependências, cobertura do contrato, nomes citados, segredos. Depois dela, cinco leitores que não escreveram as etapas revisaram as 500 (`REVISAO.md`). É revisão de texto: nenhum SQL nem código foi executado, então cada PR do executor continua sendo conferida contra o contrato.
13. Publicar no repositório por PR.
