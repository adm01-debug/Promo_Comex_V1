# Catálogo e fornecedores — de onde vem cada dado e o que o Comex guarda

Ler antes de mexer em produto, NCM, fornecedor (nacional ou exterior) ou em qualquer chave de outro
sistema. A fronteira do ecossistema é fixa: **o dono de cada dado é um só**; o Comex consome do dono e
guarda apenas a chave.

## Fronteiras do ecossistema

| Dado | Dono | O Comex guarda | Integração |
| --- | --- | --- | --- |
| Produto e NCM de catálogo | **Gifts** (Gestão de Produtos) | `gifts_produto_id`, `gifts_variante_id`; e a tabela `ncm` própria só como referência de cálculo vinda da fonte oficial | Leitura pelo Gifts com credencial própria (`GIFTS_LEITURA_URL`, `GIFTS_LEITURA_KEY`); proposta de revisão pelo evento `produto.ncm_revisao_proposta` |
| Fornecedor nacional | **Singu** (cadastro mestre) | `singu_fornecedor_id` — nunca copia o cadastro | `fornecedor_exterior.homologado` propõe cadastro no mestre; `empresa.criada`/`empresa.atualizada` mantêm o `singu_fornecedor_id` de importadores e parceiros |
| Fornecedor estrangeiro | **Comex** (D-04) | cadastro próprio no Comex | Propõe ao Singu quando o fornecedor também precisar existir lá |
| Pedido de compra nacional | **Supply** | `supply_pedido_compra_id` | — |
| Recebimento | **Estoki** | espelho: `recebimento_modo` = `comex` até a integração; depois `estoki` | O Comex só espelha; avisa chegada prevista e desembaraçada |
| Frete rodoviário | **Loggi** | — | — |
| Pagamento / financeiro | **Finance** | `finance_empresa_id` (o cadastro mestre de empresas do grupo é do Finance) | — |
| Conversa com terceiros | **Zapp** | — | `ZAPP_MENSAGENS_URL`, `ZAPP_MENSAGENS_SECRET`, `ZAPP_GRUPO_COMEX` |
| Colaboradores | Departamento Pessoal | — | — |

- **Nunca use `service_role` de outro sistema.** A integração usa a credencial própria acima (só a chave do
  dono, CNPJ alfanumérico); `VITE_*` e chaves de leitura nunca vão para o navegador além do que o contrato
  do Gifts permite.
- Quem não é dono do dado consome do dono; não cria cópia nem refaz o que outro sistema faz.

## Produto, NCM e parecer de classificação

- O Comex não cria produto: a chave é o produto/variante do Gifts (`gifts_produto_id`, `gifts_variante_id`).
- `ncm` no Comex é referência de cálculo da fonte oficial (NCM válido e a alíquota em `ncm_aliquota`, com
  vigência — ver `docs/agentes/regras-dominio.md`), não o catálogo.
- **D-06**: o parecer de classificação é do Comex; quando o parecer diverge do NCM do catálogo, o Comex
  **propõe** pelo evento `produto.ncm_revisao_proposta` e **quem decide é o Gifts**. O Comex nunca altera o
  NCM do catálogo.

## Fornecedor

- **Nacional**: o cadastro mestre é do Singu; o Comex só guarda `singu_fornecedor_id`. Quando o Gifts não
  resolve o fornecedor, o Comex consulta o Singu pelo `singu_fornecedor_id`.
- **Estrangeiro**: mora no Comex (D-04), com origem, país, contatos e dados bancários cifrados
  (`docs/agentes/regras-dominio.md`, D-12). Na homologação, o evento `fornecedor_exterior.homologado`
  propõe o cadastro ao Singu.
- Relação comercial (ouro) só é digitada após o fornecedor existir na camada prata (`relacao_comercial`,
  `docs/agentes/regras-dominio.md`).

## Pedido, recebimento e avisos

- O pedido de compra nacional é do Supply; o Comex guarda `supply_pedido_compra_id`.
- O recebimento é do Estoki. Enquanto a integração não existe, `recebimento_modo = comex` e o Comex cuida;
  depois, `estoki` e o Comex é só espelho. O Comex avisa ao Estoki a chegada prevista e a chegada
  desembaraçada; nunca grava recebimento por cima do dono.
- Aviso a pessoa ou grupo (inclusive externo) sai pelo **Zapp**; e-mail pelo **Resend** (`RESEND_API_KEY`,
  `ALERT_EMAIL_FROM`).
- Frete rodoviário é do Loggi; o Comex não cota nem contrata frete rodoviário.

## Kit do ecossistema

- No repositório: `src/vendor/promo-tarefas/` é a cópia do kit (repositório `adm01-debug/promo-tarefas`,
  versão em `.promo-tarefas.lock`; nome curto do sistema `comex`), os modelos em `supabase/promo-tarefas/`
  e as funções de tarefa/evento (`eventos-despachante`, `eventos-inbox`, `tarefas-api`, `tarefas-inbox`)
  vêm dos modelos do kit e **não são editados** (`AGENTS.md`, regra 11). Falta algo? pedido de mudança no
  repositório do kit.
- O uso do kit está em `docs/integracoes/kit_promo_tarefas.md`; o `check-promo-tarefas.mjs` confere a cópia
  contra o lock. O evento interno do kit usa as variáveis `PROMO_EVENTOS_*` e `PROMO_TAREFAS_*` (ver
  `docs/agentes/servicos-externos.md`).
