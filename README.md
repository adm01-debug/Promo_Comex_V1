# Promo_Comex_V1

Sistema de importação do ecossistema Promo Brindes. O sistema ainda não foi construído: aqui estão o plano completo de construção, em 500 etapas, e o estudo que veio antes dele: quem fornece para os concorrentes nacionais, quais plataformas de dados existem e onde achar fábricas na China.

## O que tem aqui

| Arquivo | Conteúdo |
| --- | --- |
| `plano/README.md` | **Comece aqui para construir.** Plano em 500 etapas, contrato do banco, das telas e das integrações, manual da importação e simulações. |
| `pesquisa/` | Onze relatórios: Logcomex (três), sistemas do setor, portos e estados, riscos, fontes gratuitas, padrões do ecossistema, tributos. |
| `HISTORICO.md` | Memória do estudo: objetivo, decisões, mapa de fornecedores nacionais e exportadores, sistemas avaliados com ranking, sites de fornecedores, contas abertas, pendências e próximos passos. Ler antes de pesquisar de novo. |
| `dados/fabricas_mochila_made_in_china.csv` | 100 fábricas auditadas de mochila coletadas no Made-in-China em 27/12/2026, com certificadora, tamanho, tipo de produto, preço e pedido mínimo de dois exemplos. |

## De onde vêm

- `HISTORICO.md` nasceu do documento no Claude: https://claude.ai/artifact/XQDXSc7SLnWZW96BoEn8By
- O CSV é cópia da planilha: https://claude.ai/artifact/5Bf9HqiUx9eKcFfWdQLvbL. A origem e os limites do dado estão em `dados/FONTE_fabricas_mochila.md`.

Em caso de divergência, vale o repositório.

## Regras

- Nenhum segredo entra no repositório: senha, chave de API ou código de login ficam fora.
- Fato sem evidência entra marcado como NÃO VERIFICADO.
- Atualização por PR, a cada rodada de pesquisa.
