# Regras de domínio — o que nenhum agente pode quebrar

Ler antes de mexer em processo, etapa, pagamento, declaração, câmbio, custo ou parâmetro fiscal. As decisões
do dono estão em `plano/00_VISAO_E_ARQUITETURA.md` §8 (D-01..D-14); as regras completas em
`plano/contrato/regras_complementares.md`, `plano/contrato/codigos_de_erro.md`,
`plano/contrato/permissoes.md` e no manual `plano/05_MANUAL_DA_IMPORTACAO.md`.

## Mover etapa: só pela função

- Trocar `processo_importacao.etapa` é **só** pela função de banco `mover_processo_etapa`; não existe
  `update` direto de etapa em código nenhum. A função confere o papel e chama `validar_saida_etapa`.
- O diretor não move cartão pela tela: ele **força** etapa só pelo diálogo, com motivo, e quem grava é a
  mesma função.
- A tela de kanban lê a etapa e chama a função; nunca replica a regra. Papel errado levanta **`CX000`**
  ("sem permissão"); qualquer novo código de erro nasce em `plano/contrato/codigos_de_erro.md` primeiro.

## Pagamento: travas e as duas aprovações (D-14)

- Quem decide se um pagamento pode sair é `liberar_pagamento()`, que devolve
  `{ liberado, situacao, travas: [{ codigo, mensagem }] }`. Códigos de trava (cada um com a mensagem para
  a tela):
  - `CONTA_NAO_VERIFICADA` — a conta do fornecedor ainda não foi conferida;
  - `TITULAR_DIVERGENTE` — o titular da conta não é o fornecedor;
  - `CONDICAO_NAO_CUMPRIDA` — condição do contrato não atendida;
  - `INSPECAO_REPROVADA` — inspeção reprovada (ou pendente);
  - `FALTA_SEGUNDA_APROVACAO` — falta quem aprove em segundo grau.
- **D-14 fechada**: todo pagamento ao exterior passa por **duas aprovações**.
  - `configuracao_sistema.alcada_pagamento_usd = 0` (zero) → segunda aprovação em **todo** pagamento;
  - valor positivo → segunda aprovação só **acima** da alçada;
  - vazio → morre a segunda aprovação.
  - A segunda aprovação é de pessoa **diferente** de quem liberou.
- **D-12**: dado bancário em tabela própria, cifrado (`DADOS_BANCARIOS_CHAVE` no Vault,
  `cifrar_conta`/`decifrar_conta`, leitura só por `fornecedor_dado_bancario_ler` restrita; leitura da conta
  em `audit_logs`). **Cada mudança de conta trava o pagamento** até reconferir (DEC-12).
- Aprovação e liberação nunca são feitas por `update` direto em tabela: passam pelas funções que registram
  quem e quando.

## Dado externo: três camadas

| Camada | Tabelas | Regra |
| --- | --- | --- |
| Bronze | `fonte_item_bruto` | o que o coletor trouxe, **intacto**; nunca se edita nem se apaga |
| Prata | `embarque_registro`, `homologacao_anatel`, `preco_referencia_ncm` | normalizado, com a fonte e o item bruto de origem |
| Ouro | `relacao_comercial` (e as tabelas de negócio que a consomem) | consolidado e curado pela pessoa |

- **Nunca digitar direto na camada consolidada** (ouro) sem passar pela prata: o valor digitado some na
  próxima coleta.
- O mesmo embarque vindo de duas fontes fica em **duas linhas** (uma por fonte); contagens nunca somam
  fontes diferentes. Deduplicar é papel da visão, com a fonte à vista.
- O valor do fornecedor que o importador informou é `relacao_comercial` (ouro), com data.

## Parâmetro com vigência

- Alíquota, percentual e regra fiscal vivem em tabela com **data de início**, **base legal** e **data da
  última conferência** (por exemplo `ncm_aliquota`). Nunca constante no código.
- IPI depois de **01/03/2027** só vale com linha vigente em `ncm_aliquota`; sem linha, IPI zero e o
  simulador avisa.
- CBS em **2027**: **10,4%**. O que não foi conferido vira parâmetro editável marcado "a conferir" (regra 3
  do `AGENTS.md`).
- Mudança de alíquota é nova linha com vigência; nunca se reescreve a alíquota antiga (histórico é prova).

## Motor de custo é puro

- `packages/motor-custo` (TypeScript, `decimal.js`): **sem banco e sem rede**, usado no navegador e no
  servidor e testado com casos de referência. Nenhuma regra de cálculo pode morar fora dele.
- Regimes do motor variam **por data** (DEC-06): o motor recebe a data e escolhe o regime vigente.
- O motor recebe os parâmetros já lidos; ler do banco é do chamador.

## Quem registra a declaração em cada modalidade

Domínio `modalidade_importacao`: `direta` | `conta_e_ordem` | `encomenda`.

| Modalidade | Quem importa (registra a declaração) | ICMS | Quem paga o exterior |
| --- | --- | --- | --- |
| `direta` | a própria empresa | estado da empresa | a empresa |
| `conta_e_ordem` | a trading, em nome próprio | estado da empresa (adquirente) | a empresa |
| `encomenda` | a trading, que compra com recursos dela e revende | estado da trading | a trading |

- Fora de `direta`, a importação exige `importador_registro_parceiro_id` (parceiro tipo trading) e
  `trading_contrato_id`.
- A `declaracao_importacao` guarda quem registrou em cada papel: `importador_cnpj` (quem importa), o
  `adquirente_cnpj` (quem adquire na conta e ordem) e o `encomendante_cnpj` (quem encomenda).
- `consumo_radar` é `true` nas três modalidades quando há cobertura cambial e `false` sem cobertura.
- **Radar**: o limite é o da IN RFB 1.984/2020 art. 17, em valor aduaneiro USD, somando matriz e filiais,
  em janela de seis meses.
- `registrar_declaracao(processo_id, dados jsonb)` substitui o movimento **previsto** do Radar pelo
  **realizado**; número de declaração que pertence a outro processo levanta **`CX095`**. Citação e detalhe em
  `plano/05_MANUAL_DA_IMPORTACAO.md` §1.1 e `plano/contrato/regras_complementares.md`.

## Nada é apagado; exportação desligada

- Nenhum registro some: cancela com motivo (`cancelado_em`, `cancelado_por`) e mantém a linha.
- Única exceção de exclusão: **desfazer a importação de um arquivo** — apaga só o `embarque_registro` e o
  `fonte_item_bruto` derivados daquele arquivo, numa transação, registrando em `audit_logs`.
- **Exportação de dados desligada** (DEC-11): não existe exportação. A exceção é concedida em
  `/config/usuarios`, com motivo e prazo de validade.

## Multiempresa e visibilidade

- Toda leitura de negócio passa pela RLS: `tenant_in_my_group(tenant_id)` (o usuário vê o grupo de empresas
  dele) mais a política do papel. Os papéis de tela e o que cada um alcança valem
  `plano/contrato/permissoes.md` (grupos G01–G13); a matriz tabela × papel é `docs/banco/matriz_de_permissoes.md`.
- `empresa_padrao_rotinas` é a matriz; `empresa.tenant_id = empresa_empresa_tenant_id` liga empresa e
  grupo.
- O `service_role` é do sistema (edge), nunca do navegador; `anon` não alcança dado de negócio.
