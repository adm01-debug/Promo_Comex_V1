# 09b — Plataformas de venda da China: busca de fornecedor

Nota de apoio à fase F16B (etapas E267 a E273). Complementa `07_fontes_gratuitas_e_apis.md`, seção 7, que cobre Alibaba, Made-in-China, Global Sources, 1688, IndiaMART e TradeIndia; aqui entram também DHgate, as duas portas do HKTDC e o China Goods.

## 1. As nove portas que o dono pediu

| Plataforma no sistema | Endereço | O que é | Idioma |
| --- | --- | --- | --- |
| `global_sources` | globalsources.com | Diretório de fabricantes de Hong Kong, forte em feiras e auditoria | inglês |
| `alibaba` | alibaba.com | Maior marketplace de atacado; mistura fábrica, trading e revenda | inglês |
| `made_in_china` | made-in-china.com | Foco em fabricante chinês, com área e funcionários declarados | inglês |
| `dhgate` | dhgate.com e pt.dhgate.com | Atacado em pequena quantidade; é a mesma plataforma em dois idiomas | inglês e português |
| `hktdc` | 60.hktdc.com | Portal do conselho de comércio de Hong Kong | inglês |
| `sourcing_hktdc` | sourcing.hktdc.com | Segunda porta do mesmo conselho, com perfil de fornecedor auditado | inglês |
| `c1688` | 1688.com | Atacado interno do grupo Alibaba; preço em yuan e venda só dentro da China | chinês |
| `chinagoods` | en.chinagoods.com | Portal de Yiwu, ligado ao maior mercado de pequenos produtos | inglês |
| — | (dhgate em português) | O dono listou `pt.dhgate.com` separado; é a mesma base de DHgate e por isso não vira plataforma própria | português |

`hktdc` e `sourcing_hktdc` ficam separadas porque o endereço de busca e o layout são diferentes, embora a entidade dona seja a mesma.

## 2. O que cada uma oferece para quem busca

- **Filtro de fabricante.** Alibaba e Made-in-China têm filtro "fabricante" e selo de auditoria (SGS, TÜV, Intertek). O filtro reduz muito o ruído, mas não prova fábrica: o selo é pago e cobre escopo limitado.
- **Ficha com números.** Made-in-China mostra área da fábrica, número de funcionários e anos no site na própria lista de resultado — é o que o arquivo de 100 fábricas de mochila já usa. Alibaba mostra anos, funcionários e receita declarada no perfil.
- **Preço e pedido mínimo.** Alibaba e DHgate mostram faixa de preço por quantidade; 1688 mostra preço em yuan, sem conversão, e pedido mínimo em peças.
- **Perfil auditado.** Global Sources e sourcing.hktdc.com dão peso maior a fornecedor com relatório de auditoria; servem para validar depois de achar, não tanto para descobrir.
- **1688.** Preço mais baixo do mercado interno e o mais próximo da fábrica, mas exige intermediário ou empresa com conta chinesa para comprar. Serve como referência de preço de fábrica.

## 3. API de busca para comprador

Nenhuma das nove publica API aberta de busca de fornecedor para comprador. O que existe:

- Alibaba: API para vendedor e integrador; busca para comprador, NÃO VERIFICADO.
- 1688: plataforma aberta para empresa estrangeira, NÃO VERIFICADO.
- DHgate, Made-in-China, Global Sources, HKTDC e China Goods: não localizada.
- Existe programa de afiliados com API em parte delas, voltado a publicar produto e link, não a pesquisar fornecedor.

Consequência para o projeto: **a busca em tempo real não pode depender de API**. Ela funciona por leitura da página pública de resultado, com o formato do item igual ao da E265.

## 4. Termos de uso e leitura de página

O que está escrito nos termos, conforme `07_fontes_gratuitas_e_apis.md`, seção 7:

- Alibaba: cláusula 3.2 proíbe recuperação sistemática por robô.
- Made-in-China: o acordo proíbe copiar conteúdo.
- Global Sources: permite só trechos não substanciais.
- 1688: `robots.txt` veda endereço com parâmetro.
- HKTDC, DHgate e China Goods: NÃO VERIFICADO; ler os termos antes de liberar.

Como o projeto trata isso:

1. Nenhuma plataforma é lida sem liberação registrada em `marketplace_catalogo.modo`, com nome, data e nota de quem liberou. Nasce tudo em `manual`.
2. A leitura respeita `robots.txt`, faz no máximo cinco páginas por busca e espera três segundos entre requisições: comportamento de comprador, não de varredura.
3. Nada de contornar bloqueio, captcha ou troca de endereço.
4. O caminho seguro, disponível sempre, é a busca manual com o sistema guardando o endereço e o resultado — é o que a tela `/fornecedores/busca` faz quando a plataforma está em `manual`.

## 5. O que o sistema faz com o que lê

A leitura vira `lista_sourcing` e `lista_sourcing_item`, o mesmo destino do arquivo CSV da E265. Daí em diante o fluxo é único: promover o item a fornecedor (E190), ler o perfil completo (E271) e comparar. Preço em yuan fica com a moeda gravada, sem conversão automática: converter é decisão do câmbio do dia, feita em outro ponto.

## 6. O que ainda falta conferir

- Termos de uso de DHgate, 60.hktdc.com, sourcing.hktdc.com e en.chinagoods.com: ler e transcrever para `marketplace_catalogo.termos_uso_md`.
- Estrutura de página (seletores) de cada plataforma: capturar a página de busca e gravar em fixture, com a data no cabeçalho.
- Exigência de cadastro para ver preço: Alibaba esconde parte do preço sem sessão; DHgate e 1688 idem. Sem sessão, o item entra sem preço e a tela mostra "preço no site".
- Se existe programa de afiliado com API utilizável em alguma delas: a E272 confere a leitura, mas a API só entra se o dono liberar.