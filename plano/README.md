# Plano de implementação do Promo Comex V1

Plano completo para construir o sistema de importação da Promo Brindes, em 500 etapas numeradas. Quem arquitetou não executa: o plano foi escrito para que um modelo de IA mais barato, operando pelo Copilot local, implemente etapa por etapa sem precisar adivinhar nada.

## 1. Como o plano está organizado

| Arquivo ou pasta | O que é | Quando ler |
| --- | --- | --- |
| `plano/00_VISAO_E_ARQUITETURA.md` | O que o sistema faz, módulos, arquitetura, decisões e pontos em aberto para o dono | Uma vez, antes de tudo |
| `plano/01_ANALISE_DOS_SISTEMAS.md` | O que Logcomex e os demais sistemas fazem e o que copiamos de cada um | Uma vez |
| `plano/05_MANUAL_DA_IMPORTACAO.md` | Como uma importação acontece, etapa por etapa, com o que conferir e o que dá errado | Antes das fases de processo e das cargas |
| `plano/contrato/` | **A fonte da verdade**: tabelas, colunas, domínios, visões, funções, telas, funções de borda, eventos, variáveis e o motor de custo | Sempre, na etapa que tocar o assunto |
| `plano/ROTEIRO_parte1.md` e `ROTEIRO_parte2.md` | As 500 etapas em uma linha cada, por fase, com os itens do contrato que cada uma implementa | Para se localizar |
| `plano/etapas/` | **As 500 etapas completas**, um arquivo por fase | A etapa da vez |
| `plano/CHECKLIST.md` | As 500 caixas para marcar | Ao concluir cada etapa |
| `plano/contrato/regras_complementares.md` e `codigos_de_erro.md` | Respostas únicas para pontos que geravam dúvida, e os códigos de erro | Sempre |
| `plano/simulacoes/RELATORIO.md` | O que as simulações acharam no plano e como foi corrigido | Antes de mexer no contrato |
| `plano/ferramentas/` | Validador do plano e simulador de cenários | Ao mudar o contrato |
| `plano/PLANO_DO_PLANO.md` | Como este plano foi construído e conferido | Se quiser auditar o plano |
| `pesquisa/` | Os relatórios de pesquisa com as fontes | Quando a etapa citar |

Regra de precedência: se uma etapa e o contrato divergirem, **vale o contrato**. Se o contrato e o molde do ecossistema (`Promo_Supply_V2`, kit `promo-tarefas`) divergirem em convenção técnica, vale o molde. Toda divergência encontrada é relatada na PR, não resolvida em silêncio.

## 2. As fases

| Fase | Assunto | Etapas | Quantidade |
| --- | --- | --- | --- |
| F00 | Preparação do repositório e do ambiente | E001–E014 | 14 |
| F01 | Supabase: projeto, molde do ecossistema e base de segurança | E015–E032 | 18 |
| F02 | Banco: tabelas transversais | E033–E040 | 8 |
| F03 | Banco: tabelas de referência | E041–E060 | 20 |
| F04 | Banco: empresas, parceiros e produtos | E061–E070 | 10 |
| F05 | Banco: fornecedores no exterior e compra | E071–E090 | 20 |
| F06 | Banco: inteligência de mercado | E091–E108 | 18 |
| F07 | Banco: processo de importação | E109–E126 | 18 |
| F08 | Banco: logística, embarque e rastreio | E127–E136 | 10 |
| F09 | Banco: aduana, licenças e fiscal | E137–E146 | 10 |
| F10 | Banco: financeiro, câmbio, custos e simulações | E147–E158 | 12 |
| F11 | Banco: conhecimento, riscos e alertas | E159–E166 | 8 |
| F12 | Banco: chaves tardias, funções, gatilhos e visões | E167–E196 | 30 |
| F13 | Banco: auditoria de permissões, testes e cargas iniciais | E197–E220 | 24 |
| F14 | Funções de borda: base comum e motor de cálculo | E221–E234 | 14 |
| F15 | Conectores de fontes abertas e oficiais | E235–E250 | 16 |
| F16 | Conectores de fontes pagas, rastreio e arquivos | E251–E266 | 16 |
| F16B | Busca de fornecedores nas plataformas de venda da China | E267–E273 | 7 |
| F17 | Funções de negócio, avisos, IA e links públicos | E274–E291 | 18 |
| F18 | Integração com o ecossistema | E292–E301 | 10 |
| F19 | Front: fundação | E302–E323 | 22 |
| F20 | Front: acesso, início e painel | E324–E335 | 12 |
| F21 | Front: Kanban e visões de processos | E336–E357 | 22 |
| F22 | Front: detalhe do processo | E358–E381 | 24 |
| F23 | Front: inteligência de mercado | E382–E401 | 20 |
| F24 | Front: fornecedores e compra | E402–E421 | 20 |
| F25 | Front: financeiro, simuladores e ferramentas | E422–E441 | 20 |
| F26 | Front: conhecimento, cadastros, relatórios, configurações e telas públicas | E442–E463 | 22 |
| F27 | Testes e qualidade | E464–E477 | 14 |
| F28 | Documentação | E478–E487 | 10 |
| F29 | Segurança, publicação e operação | E488–E497 | 10 |
| F30 | Carga real e primeira importação assistida | E498–E507 | 10 |
| | **Total** | | **507** |

Entregas intermediárias que já servem ao dono, antes do fim:
- Fim da F13: banco completo, com o conhecimento do setor carregado.
- Fim da F16: fontes de dados funcionando; dá para importar os embarques da XBZ e ver os pares importador e fornecedor direto no banco.
- Fim da F22: Kanban e processo completos na tela.
- Fim da F25: simulador e comparador de porto, estado e modalidade.

## 3. Regras do executor

1. **Uma etapa por vez, na ordem.** Não pular. Etapa só começa com todas as dependências marcadas em `PROGRESSO.md`.
2. **Antes de codificar**, ler a etapa inteira e os trechos do contrato que ela cita. Não inventar tabela, coluna, rota, nome de função nem valor de domínio: usar os do contrato.
3. **Não inventar fato externo.** Endereço de API, campo de resposta, alíquota e regra fiscal vêm da pesquisa citada na etapa, e são conferidos com uma chamada real ou na fonte oficial antes de entrar no código. O que não der para conferir entra como parâmetro editável marcado "a conferir", nunca como constante.
4. **Git**: branch `claude/<tipo>-<slug>-<AAMMDD-HHMM>` a partir de `main` atualizado (trocar `claude` pelo nome do agente executor se o dono definir outro); nunca commitar em `main`; só escrever em branch criada na própria sessão; commit em português no formato `<tipo>(<escopo>): <assunto>`; uma etapa ou um grupo pequeno de etapas da mesma fase por PR; PR com a causa e com a evidência do que foi verificado.
5. **Fica aberta para o dono, sem mesclar**: qualquer PR com migração a aplicar em banco de produção, com arquivo em `.github/`, com segredo, com infraestrutura, com custo, com exclusão de dado ou com mudança em outro repositório do ecossistema.
6. **Segredo nunca** entra em código, commit, PR, log ou resposta. Só em variável de ambiente.
7. **Diff mínimo**: fazer o que a etapa pede e nada além. Achou outro problema, anotar em `PROGRESSO.md` na seção "Achados", não consertar.
8. **Pronto de verdade**: a etapa só é marcada quando todos os itens de "Pronto quando" foram conferidos e a saída do comando de verificação foi colada na PR. Nunca escrever "testado" sem ter rodado.
9. **Travou**: sem acesso, ferramenta com erro, contrato ambíguo ou dependência quebrada, parar, registrar o erro exato em `PROGRESSO.md` e avisar o dono. Não contornar regra.
10. **Nada é apagado** no banco: cancelar com motivo. **Exportação desligada por padrão**: só com exceção vigente dada pelo dono, e sempre com registro.
11. **Kit do ecossistema**: a cópia em `src/vendor/promo-tarefas/` e os modelos do kit não são editados. O que faltar vira pedido de mudança no repositório do kit.
12. **Outros repositórios**: o executor só escreve em `Promo_Comex_V1`. Mudança necessária em outro sistema vira PR separada naquele repositório, aberta e deixada para o dono.

## 4. Formato de cada etapa

```
### E123 — Título
- **Fase:** F07 · **Tipo:** banco
- **Depende de:** E112, E117
- **Contrato:** tabela `processo_item` (plano/contrato/dados_06_processo.md)
- **Arquivos:** caminhos a criar ou alterar

**O que fazer**
1. Passos numerados, na ordem, com os nomes exatos.

**Detalhes que não podem faltar**
- Regras, casos de borda, mensagens de erro, estados da tela.

**Pronto quando**
- [ ] Critérios objetivos, conferíveis um a um.

**Como verificar**
Comando ou roteiro e o resultado esperado.

**Não fazer**
- Limites de escopo da etapa.
```

Tipos de etapa: `preparo`, `infra`, `banco`, `borda` (função de borda), `motor` (motor de custo), `integracao`, `front` (componente ou base do front), `tela`, `dados` (carga), `teste`, `doc`.

## 5. Critérios gerais por tipo

Valem para toda etapa do tipo, além do "Pronto quando" da própria etapa. A etapa não os repete.

**banco**
- Migração em `supabase/migrations/AAAAMMDDHHMMSS_<slug>.sql`, idempotente, na ordem de blocos de `dados_00_convencoes.md`, com bloco de prova no fim e arquivo de reversão em `supabase/rollbacks/`.
- Tabela com as colunas do contrato, na ordem do contrato, mais as colunas padrão; comentário em português na tabela e em cada coluna.
- `GRANT`, RLS ligada e políticas da matriz de permissões na mesma migração; política restritiva de empresa em tabela com `tenant_id`.
- Gatilhos padrão ligados; índices do contrato criados.
- `supabase db reset` aplica tudo do zero sem erro; tipos TypeScript regenerados e commitados.
- Teste pgTAP da etapa em `supabase/tests/`, cobrindo estrutura, restrições e, quando houver regra, o caso feliz e ao menos dois casos de recusa.

**borda**
- Pasta `supabase/functions/<nome>/` com `index.ts`, `schema.ts` e `index.test.ts`; usa só os módulos de `_shared`.
- Autenticação declarada em `supabase/config.toml`, com comentário, quando `verify_jwt = false`.
- Entrada validada com zod; erro no contrato único; resposta com cabeçalhos de segurança; CORS por lista.
- Idempotente em toda gravação; chamada externa com tempo limite, novas tentativas e registro em `integracao_chamada_log`.
- Variáveis novas acrescentadas a `.env.example` e à lista de `plano/contrato/integracoes.md`, se faltarem.
- `deno test` da função verde, com a fonte externa simulada por resposta gravada.

**front e tela**
- Arquivos em `src/features/<domínio>/` e `src/pages/<rota>/`, no molde do Supply; rota registrada em `src/routes/` com os papéis.
- Dados por TanStack Query; nenhuma regra de negócio na tela: chama visão ou função do contrato.
- Três estados: carregando, vazio e erro; mais o estado sem permissão quando o papel não alcança.
- Formulário com react-hook-form e zod; mensagens de erro em português por campo.
- Filtros na URL; paginação no servidor em toda lista.
- Funciona por teclado; contraste e rótulos conferidos; largura de 360 px sem quebra.
- Textos em `src/locales/pt/`; valores de domínio vindos de `src/dominio/valores.ts`.
- Teste de componente do fluxo principal e do estado de erro.

**dados**
- Carga em arquivo versionado (`supabase/seeds/<assunto>.sql` ou `.json` com script), idempotente, repetível sem duplicar.
- Cada linha de regra fiscal com base legal, fonte e data de conferência.
- Contagem esperada declarada na etapa e conferida por consulta.
- O que a pesquisa marcou como NÃO VERIFICADO entra marcado como "a conferir" e nunca como fato.

**teste**
- Roda no comando padrão (`npm run verificar`) e na integração contínua.
- Falha de verdade quando o comportamento quebra (provar removendo a regra uma vez).

**doc**
- Em português, com caminhos completos, sem segredo, gerada por script quando o conteúdo deriva do código ou do banco.

## 6. Como marcar o progresso

- `PROGRESSO.md` na raiz do repositório: uma linha por etapa concluída, com data, PR e a evidência.
- `plano/CHECKLIST.md`: marcar a caixa da etapa na mesma PR.
- Seção "Achados" em `PROGRESSO.md` para o que foi visto e não era da etapa.
- Seção "Decisões pendentes do dono" para o que travou esperando decisão.

## 7. Glossário mínimo para ler o plano

O manual e o glossário completos ficam dentro do sistema. Para ler o plano basta: **processo** é uma importação, do planejamento ao encerramento; **etapa** é uma coluna do Kanban; **marco** é uma data importante do processo; **fonte** é um serviço externo de dados; **camada bronze, prata e ouro** são o dado bruto, o normalizado e o consolidado; **kit** é o componente compartilhado do ecossistema (acessos, eventos, tarefas, chaves); **molde** é o `Promo_Supply_V2`.

Antes de escolher estado ou modalidade, o dono leva `PERGUNTAS_AO_CONTADOR.md` ao contador.
