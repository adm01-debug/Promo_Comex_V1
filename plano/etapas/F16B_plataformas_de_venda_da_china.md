# F16B — Busca de fornecedores nas plataformas de venda da China

Objetivo da fase: buscar fornecedor em tempo real nas nove plataformas que o dono usa para prospectar e validar fábrica — Global Sources (`globalsources.com`), Alibaba (`alibaba.com`), Made-in-China (`made-in-china.com`), DHgate (`dhgate.com` e `pt.dhgate.com`, a mesma plataforma em dois idiomas), HKTDC (`60.hktdc.com` e `sourcing.hktdc.com`, duas portas do mesmo conselho de Hong Kong), 1688 (`1688.com`) e China Goods (`en.chinagoods.com`) — inclusive nas que não publicam API de busca para comprador. Decisão do dono, 27/12/2026: usar leitura de página pública, com ritmo e limite que não sobrecarregam o site, e API de parceiro apenas onde existir e o dono liberar. Precisa existir antes: a base das funções de borda (E221 a E228), o catálogo de fontes (E250), as tabelas de sourcing e o conector de listas de marketplace (E080, E265) e as funções de promoção de item (E190). No fim da fase o sistema busca por um termo nas nove plataformas, grava o resultado como lista de candidatos, lê o perfil do escolhido e alerta quando um site muda e a leitura para de funcionar. Para conferir a fase inteira no banco local, sem internet: rodar os testes de borda e de banco, e abrir `/fornecedores/busca` com a plataforma liberada em ambiente de teste.

Contrato desta fase: `plano/contrato/integracoes.md` (seção 2.3, bordas de marketplace), `plano/contrato/dados_05_sourcing.md` (tabelas `marketplace_catalogo`, `busca_plataforma` e `busca_plataforma_passo`, domínio `plataforma_fornecedor`), `plano/contrato/dados_11_visoes_e_funcoes.md` (função `consolidar_busca_plataforma`), `plano/contrato/telas_2_inteligencia_fornecedores.md` (`/fornecedores/busca`) e `plano/contrato/permissoes.md` (grupo G07). Pesquisa: `pesquisa/07_fontes_gratuitas_e_apis.md` (seção 7, termos de uso de cada plataforma) e `pesquisa/09b_plataformas_chinesas_de_venda.md`.

## Regras comuns desta fase

- Nenhuma plataforma é lida enquanto `marketplace_catalogo.modo` estiver em `manual` ou `nao_liberado`: a liberação tem nome de quem liberou, data e nota. A busca continua possível pelo endereço pronto que a pessoa abre no navegador.
- A leitura respeita `robots.txt`, faz no máximo `paginas_por_busca` páginas por busca e espera `intervalo_ms` entre requisições. Nada de varredura, de trocar de endereço para escapar de bloqueio nem de resolver captcha.
- Dado lido de página é dado declarado pelo fornecedor: todo texto que o acompanha diz isso, e nenhum campo vazio é preenchido por dedução.
- O resultado da busca vira `lista_sourcing` e `lista_sourcing_item`, o mesmo formato da E265. Assim a promoção a fornecedor é sempre a mesma (E190), venha de arquivo, de serviço pago ou de leitura.
- Toda leitura deixa rastro em `busca_plataforma_passo`, para que "não achou" seja diferente de "não conseguiu ler".

## Notas de revisão

- E274: o modo de todas as plataformas nasce `manual`; a E280 é quem cadastra as nove e a decisão de liberar é do dono, por plataforma.
- E276: a busca não roda em segundo plano; a chamada espera a leitura e tem teto de tempo por plataforma.
- E278: a leitura de perfil cria rascunho, nunca fornecedor publicado.
- E279: falha de rede não é seletor quebrado; a distinção evita trocar configuração boa por causa de instabilidade do site.

### E267 — Criar o catálogo de leitura das plataformas chinesas de venda
- **Fase:** F16B · **Tipo:** banco
- **Depende de:** E030, E035, E080, E094, E190, E221, E238, E250
- **Contrato:** tabelas `marketplace_catalogo`, `busca_plataforma` e `busca_plataforma_passo`, domínio `plataforma_fornecedor` (`plano/contrato/dados_05_sourcing.md`); bordas `marketplace-buscar`, `marketplace-perfil-ler` e `marketplace-conferir` (`plano/contrato/integracoes.md`, seção 2.3); termos de uso em `pesquisa/07_fontes_gratuitas_e_apis.md`, seção 7, e `pesquisa/09b_plataformas_chinesas_de_venda.md`
- **Arquivos:** `supabase/migrations/<data>_marketplace_catalogo.sql`, `supabase/tests/marketplace_catalogo.test.sql`

**O que fazer**
1. Ampliar o domínio `plataforma_fornecedor` com `dhgate`, `hktdc`, `sourcing_hktdc` e `chinagoods`. Confirmar que `alibaba`, `made_in_china`, `global_sources` e `c1688` já existem desde E030 e não mudam de nome: os dados antigos continuam válidos.
2. Criar `marketplace_catalogo` com as colunas do contrato: chave natural `plataforma`, país, idiomas, endereço base, molde de busca com `{termo}`, `{pagina}` e `{filtros}`, parâmetros por plataforma, seletores de leitura, limite de páginas e espera entre requisições, `respeita_robots`, termos de uso, e o modo em `manual`, `leitura_publica`, `api_parceiro` ou `nao_liberado`.
3. O modo nasce `manual` para todas: nenhuma plataforma é lida sem decisão registrada em `liberado_por_id`, `liberado_em` e `nota_liberacao_md`.
4. Criar `busca_plataforma` com `termo_normalizado` gerado por gatilho com `unaccent` e `lower`, e `busca_plataforma_passo` com a chave composta `(busca_id, ordem)`.
5. RLS nas três: leitura para os papéis do grupo G07; escrita só por `service_role`, porque quem grava é a função de borda. Ajustar linha do grupo G07 no arquivo `permissoes.md` para as três tabelas novas.
6. Escrever os testes de banco: domínio recusando valor fora da lista; `termo_normalizado` tirando acento e maiúscula; escrita direta por `authenticated` recusada com 42501.

**Detalhes que não podem faltar**
- `paginas_por_busca` padrão 5 e `intervalo_ms` padrão 3000: a leitura tem que parecer um comprador, não uma varredura.
- `respeita_robots` sempre verdadeiro e sem forma de desligar pela tela; só por migração e com nota.
- `seletores` em `jsonb` para que a quebra de um site se conserte em dado, não em código novo.
- `conferido_estado` só aceita `ok`, `seletor_quebrado`, `bloqueio` ou `nao_verificado`, e nasce `nao_verificado`.
- Índice por `(plataforma, termo_normalizado)` em `busca_plataforma` para reaproveitar busca repetida do mesmo termo no mesmo dia.

**Pronto quando**
- [ ] `select unnest(enum_range(null::plataforma_fornecedor));` devolve os treze valores, com `dhgate`, `hktdc`, `sourcing_hktdc` e `chinagoods`.
- [ ] Teste: inserir em `marketplace_catalogo` com `plataforma = 'mercado_livre'` falha com 23514.
- [ ] Teste: inserir busca com `termo = 'Mochila Escolar'` grava `termo_normalizado = 'mochila escolar'`.
- [ ] Teste: `insert` em `marketplace_catalogo` como `authenticated` falha com 42501.
- [ ] `marketplace_catalogo` criada vazia e sem nenhuma plataforma em modo diferente de `manual`.

**Como verificar**
`npx supabase db reset` aplica a migração sem erro; `npm run teste:banco` passa; `select plataforma, modo, paginas_por_busca, intervalo_ms from marketplace_catalogo;` devolve zero linhas.

**Não fazer**
- Não cadastrar as nove plataformas aqui: é a E273.
- Não ligar leitura de nenhuma plataforma.
- Não renomear `c1688` para `1688`: o valor já está no plano e em dado de exemplo.

### E268 — Criar o leitor de páginas públicas de marketplace
- **Fase:** F16B · **Tipo:** borda
- **Depende de:** E221, E222, E223, E224, E225, E226, E250, E267
- **Contrato:** tabelas `marketplace_catalogo`, `busca_plataforma_passo` e `lista_sourcing_item` (`plano/contrato/dados_05_sourcing.md`); módulo `_shared/leitor_pagina.ts`
- **Arquivos:** `supabase/functions/_shared/leitor_pagina.ts`, `supabase/functions/_shared/leitor_pagina.test.ts`, `supabase/functions/_shared/fixtures/alibaba_busca.html`, `supabase/functions/_shared/fixtures/made_in_china_busca.html`, `supabase/functions/_shared/fixtures/1688_busca.html`

**O que fazer**
1. Criar `_shared/leitor_pagina.ts` com uma função `lerPagina(url, catalogo)` que: confere `robots.txt` do domínio (cache de 1 dia), espera o `intervalo_ms`, faz uma requisição `GET` com cabeçalho de navegador comum, mede o tempo, e devolve o HTML ou um erro tipado.
2. Criar `extrairItens(html, seletores)` que aplica os seletores do catálogo e devolve, por item, nome, `url_perfil`, preço, pedido mínimo, cidade e selos quando existirem na lista.
3. Tratar os três casos de bloqueio: página com aviso de captcha ou verificação, resposta 403 ou 429, e página que carrega por script e chega sem os itens. Cada um vira um `situacao` próprio em `busca_plataforma_passo` (`bloqueio_do_site` ou `fora_do_padrao`) e nunca vira erro genérico.
4. Limitar o corpo lido a 3 MB e o tempo da requisição a 20 segundos; nada de seguir redirecionamento para outro domínio.
5. Salvar as três fixtures de página de busca como estão, sem reescrever: são o que prova a leitura. Gravar também a data da captura num comentário no início de cada uma.

**Detalhes que não podem faltar**
- Um único cabeçalho de navegador por plataforma em `catalogo.parametros.cabecalho`, sem segredo.
- Nunca enviar `cookie` de conta: a leitura é de página pública, sem sessão de usuário.
- Não resolver captcha, não contornar bloqueio e não trocar de endereço para escapar: o leitor para e registra.
- Preço em moeda da plataforma: quando for `CNY`, guardar o valor bruto e a moeda no item; conversão é de outro ponto.
- Nenhum seletor pode ficar no código; tudo vem do catálogo.

**Pronto quando**
- [ ] Teste: cada uma das três fixtures gera ao menos 3 itens, com nome e `url_perfil`.
- [ ] Teste: fixture com aviso de verificação devolve `bloqueio_do_site` e zero itens, sem exceção.
- [ ] Teste: resposta 429 devolve o erro tipado `LimiteDoSite` e espera antes da próxima.
- [ ] Teste: `robots.txt` que veda o endereço de busca impede a requisição.
- [ ] `deno test supabase/functions/_shared/leitor_pagina.test.ts` passa sem rede.

**Como verificar**
`deno test supabase/functions/_shared` passa; `deno lint` e `deno fmt --check` limpos; um teste com `--allow-net` desligado prova que nenhuma leitura sai para a internet durante os testes.

**Não fazer**
- Não usar navegador automatizado (Playwright ou semelhante) dentro da função.
- Não usar serviço de terceiro neste passo.
- Não raspar perfil de fornecedor aqui: é a E271.

### E269 — Criar a busca de fornecedor em tempo real nas plataformas
- **Fase:** F16B · **Tipo:** borda
- **Depende de:** E221, E222, E223, E224, E225, E226, E238, E250, E267, E268
- **Contrato:** borda `marketplace-buscar` (`plano/contrato/integracoes.md`, seção 2.3); tabelas `busca_plataforma`, `busca_plataforma_passo`, `lista_sourcing` e `lista_sourcing_item` (`plano/contrato/dados_05_sourcing.md`); `fonte_dados` e `fonte_execucao` (`plano/contrato/dados_04_inteligencia.md`)
- **Arquivos:** `supabase/functions/marketplace-buscar/index.ts`, `supabase/functions/marketplace-buscar/schema.ts`, `supabase/functions/marketplace-buscar/servico.ts`, `supabase/functions/marketplace-buscar/index.test.ts`

**O que fazer**
1. Entrada `{ termo, plataformas: string[], filtros?: {...}, paginas?: number, max_resultados?: number }`, com as regras de papel do grupo G07 e `verify_jwt = true`.
2. Recusar plataforma cujo `modo` seja `manual` ou `nao_liberado` com 403 `PLATAFORMA_NAO_LIBERADA`, antes de qualquer requisição.
3. Por plataforma: montar o endereço pelo molde do catálogo, chamar o leitor da E268, paginar até `paginas_por_busca`, converter cada item para `lista_sourcing_item` e gravar um `busca_plataforma_passo` por etapa (`abrir`, `buscar`, `listar`, `paginar`).
4. Abrir `busca_plataforma` com estado `buscando`, atualizar para `concluida`, `concluida_com_avisos`, `falhou` ou `bloqueada_por_termos`, e gravar `duracao_ms`, `itens_encontrados` e `motivo_falha_md`.
5. Reaproveitar busca igual: mesmo termo normalizado na mesma plataforma no mesmo dia devolve a busca existente com 200 e `reaproveitada: true`, sem bater no site de novo.
6. Preencher `lista_sourcing` com o nome "Busca {termo} em {plataforma}", `produto_buscado`, `plataforma`, `url_busca`, `coletada_em`, `total_na_fonte` quando a página informa e `limites_md` padrão do catálogo.

**Detalhes que não podem faltar**
- Limite de 3 plataformas por chamada e 20 buscas por usuário por dia, contado em `busca_plataforma.buscado_por_id`: protege o servidor da plataforma e o custo de tempo.
- Uma plataforma que falha não derruba as outras: o retorno traz o resultado por plataforma.
- `tem_trading_no_nome` calculado igual à E265, para os dois caminhos gerarem item comparável.
- Preço e pedido mínimo no mesmo formato da E265, inclusive `7.89-8.92` e `200 Pieces`.
- Termo vazio, com menos de 3 letras ou com `*` devolve 422.
- Gravar em `fonte_dados`/`fonte_execucao` a execução pelo executor de fonte, para a busca aparecer no painel de fontes.

**Pronto quando**
- [ ] Teste: busca em plataforma `manual` recebe 403 `PLATAFORMA_NAO_LIBERADA` e nenhuma requisição é feita.
- [ ] Teste: com duas plataformas liberadas e uma fixture, grava dois `busca_plataforma` e os itens com `posicao` contínua.
- [ ] Teste: a mesma busca no mesmo dia devolve `reaproveitada: true` e não chama o leitor.
- [ ] Teste: plataforma que responde 429 fecha `concluida_com_avisos` e a outra fecha `concluida`.
- [ ] Teste: `plataformas` com quatro nomes recebe 422.
- [ ] Papel leitor recebe 403.

**Como verificar**
`deno test supabase/functions/marketplace-buscar` passa; no banco local, `select plataforma, estado, itens_encontrados from busca_plataforma order by executada_em desc limit 3;` e `select count(*) from lista_sourcing_item;` batem com o retorno da função.

**Não fazer**
- Não raspar perfil, só a lista de resultado.
- Não criar `fornecedor_exterior`: promoção é da E190.
- Não agendar busca recorrente: não foi pedido e multiplicaria carga nas plataformas.

### E270 — Criar consolidar_busca_plataforma
- **Fase:** F16B · **Tipo:** banco
- **Depende de:** E035, E080, E167, E190, E267
- **Contrato:** função `consolidar_busca_plataforma(p_busca_id uuid)` (`plano/contrato/dados_11_visoes_e_funcoes.md`); borda `marketplace-buscar` (E269)
- **Arquivos:** `supabase/migrations/<data>_consolidar_busca_plataforma.sql`, `supabase/tests/consolidar_busca_plataforma.test.sql`

**O que fazer**
1. Criar a função `consolidar_busca_plataforma(p_busca_id uuid)` com `SECURITY DEFINER`, `SET search_path = public, pg_temp`, devolvendo a lista de candidatos criada.
2. Fechar a busca: contar itens, marcar repetição do mesmo `url_perfil` dentro da busca como `descartado` com motivo `repetido_no_resultado`, e respeitar o teto de `max_resultados`.
3. Montar `limites_md` com o padrão da plataforma mais o aviso de que os dados são declarados pelo fornecedor.
4. Gravar `lista_id`, `itens_lidos`, `concluida_em` e estado `concluida` quando não houver aviso.
5. Guardas: recusar busca inexistente, busca já consolidada (`lista_id` preenchido) e busca em estado diferente de `buscando` ou `falhou`; exige papel do grupo G07.

**Detalhes que não podem faltar**
- Chamada duas vezes devolve a mesma lista, sem duplicar item.
- Comparar também `nome_bruto` normalizado, não só o endereço: o mesmo fornecedor aparece com dois endereços.
- Ordenar os itens por `menor_preco_usd` quando houver, mantendo `posicao` contínua.
- Não apagar item: o descarte é `status = 'descartado'` com motivo.

**Pronto quando**
- [ ] Teste: busca com 10 itens e 2 endereços repetidos devolve lista com 10 itens e 2 descartados.
- [ ] Teste: segunda chamada devolve o mesmo identificador e não muda a contagem.
- [ ] Teste: busca inexistente falha com mensagem clara e não cria nada.
- [ ] Teste: `authenticated` de papel leitor recebe 42501.

**Como verificar**
`npm run teste:banco` passa; no banco local, `select consolidar_busca_plataforma('<id>');` duas vezes seguidas devolve o mesmo `lista_id` e `select count(*) from lista_sourcing_item where lista_id = '<lista>';` não muda.

**Não fazer**
- Não promover item a fornecedor.
- Não recalcular preço nem câmbio.
- Não criar gatilho automático de consolidação.

### E271 — Criar a leitura de perfil de fornecedor pela página da plataforma
- **Fase:** F16B · **Tipo:** borda
- **Depende de:** E221, E222, E223, E224, E225, E226, E238, E250, E267, E268
- **Contrato:** borda `marketplace-perfil-ler` (`plano/contrato/integracoes.md`, seção 2.3); tabelas `fornecedor_exterior` e `fornecedor_perfil_plataforma` (`plano/contrato/dados_05_sourcing.md`); tabela `marketplace_catalogo` (E267)
- **Arquivos:** `supabase/functions/marketplace-perfil-ler/index.ts`, `supabase/functions/marketplace-perfil-ler/seletores.ts`, `supabase/functions/marketplace-perfil-ler/index.test.ts`, `supabase/functions/marketplace-perfil-ler/fixtures/perfil_alibaba.html`, `supabase/functions/marketplace-perfil-ler/fixtures/perfil_made_in_china.html`

**O que fazer**
1. Entrada `{ url_perfil, plataforma, fornecedor_id? }`. Ler a página com o leitor da E268, aplicando os seletores de perfil do catálogo.
2. Extrair o que estiver na página: nome, país, província, cidade, funcionários, área em metros quadrados, anos na plataforma, auditora, selos, tempo de resposta e exemplos de produto com preço e pedido mínimo.
3. Sem `fornecedor_id`, criar `fornecedor_exterior` como rascunho, com `origem = 'marketplace'`, `nome` e o resto preenchido; com `fornecedor_id`, atualizar só os campos vazios e nunca sobrescrever dado digitado por pessoa (registrar em `fornecedor_perfil_plataforma` o que veio da página).
4. Devolver o que foi preenchido, o que ficou vazio e o trecho não encontrado, para a tela mostrar o que falta.
5. Reaproveitar leitura recente: perfil lido nas últimas 24 horas devolve o registro, com `reaproveitado: true`.

**Detalhes que não podem faltar**
- Rascunho nasce com `status = 'rascunho'` e nunca vai para lista pública.
- Campos que a página não traz ficam nulos, não zero nem texto vazio.
- Nome com `Trading`, `Import & Export`, `Imp. & Exp.` ou `Supply Chain` marca `tem_trading_no_nome`, igual à E265.
- Endereço de perfil fora dos domínios do catálogo é recusado com 422: impede a função de virar proxy de qualquer site.
- Nenhuma chamada de contato: a função lê, não envia mensagem ao fornecedor.

**Pronto quando**
- [ ] Teste: fixture do Alibaba cria rascunho com nome, cidade, funcionários e anos na plataforma.
- [ ] Teste: `url_perfil` de domínio desconhecido recebe 422, sem requisição.
- [ ] Teste: com `fornecedor_id` de registro que já tem nome digitado, o nome não é sobrescrito.
- [ ] Teste: perfil lido hoje devolve `reaproveitado: true`.
- [ ] Teste: registro fica `status = 'rascunho'`.

**Como verificar**
`deno test supabase/functions/marketplace-perfil-ler` passa; no banco local, `select nome, pais, cidade, funcionarios, status from fornecedor_exterior order by criado_em desc limit 1;` mostra o que veio da página e `select * from fornecedor_perfil_plataforma;` guarda a origem.

**Não fazer**
- Não publicar fornecedor nem enviar mensagem.
- Não preencher dado por dedução: campo sem leitura fica nulo.
- Não usar serviço de terceiro.

### E272 — Criar a rotina semanal que confere os seletores das plataformas
- **Fase:** F16B · **Tipo:** borda
- **Depende de:** E223, E224, E225, E226, E250, E266, E267, E268
- **Contrato:** borda `marketplace-conferir` (`plano/contrato/integracoes.md`, seção 2.3); campos `conferido_em` e `conferido_estado` de `marketplace_catalogo` (E267); rotina registrada em `fonte_rotina` (`plano/contrato/dados_04_inteligencia.md`)
- **Arquivos:** `supabase/functions/marketplace-conferir/index.ts`, `supabase/functions/marketplace-conferir/index.test.ts`, `supabase/migrations/<data>_rotina_marketplace_conferir.sql`

**O que fazer**
1. Para cada plataforma com `modo = 'leitura_publica'`, abrir a página de busca padrão do catálogo com o termo fixo `school bag` e aplicar os seletores.
2. Contar os itens: três ou mais, `ok`; um ou dois, `fora_do_padrao` e alerta; zero, `seletor_quebrado` e alerta; aviso de verificação ou 403, `bloqueio`.
3. Gravar `conferido_em` e `conferido_estado`, e abrir aviso na central de alertas (E266) somente na mudança de estado, sem repetir o mesmo aviso toda semana.
4. Registrar a rotina em `fonte_rotina` para rodar semanalmente, dia e hora fixos, uma plataforma por vez com a espera do catálogo entre elas.
5. Guarda de papel: administrador executa na hora; a rotina roda como serviço.

**Detalhes que não podem faltar**
- Conferência não grava `lista_sourcing` nem item: é só prova de leitura.
- Falha de rede não vira `seletor_quebrado`: isso seria falso alarme; fica `nao_verificado` e tenta de novo na semana seguinte.
- Tempo total limitado a 5 minutos; plataforma que não responder fica `nao_verificado` e não trava as demais.
- Sem escrita em `marketplace_catalogo` além de `conferido_em` e `conferido_estado`.

**Pronto quando**
- [ ] Teste: fixture com 3 itens grava `conferido_estado = 'ok'` e não abre aviso.
- [ ] Teste: fixture sem itens grava `seletor_quebrado` e abre um aviso.
- [ ] Teste: erro de rede grava `nao_verificado`.
- [ ] Teste: duas semanas seguidas com o mesmo estado quebrado abrem um aviso só.
- [ ] `select count(*) from fonte_rotina where codigo = 'marketplace_conferir';` devolve 1.

**Como verificar**
`deno test supabase/functions/marketplace-conferir` passa; `select plataforma, conferido_em, conferido_estado from marketplace_catalogo order by conferido_em desc;` mostra o carimbo de cada uma depois de rodar `select marketplace_conferir();` ou chamar a função.

**Não fazer**
- Não corrigir seletor sozinho nem por IA sem revisão.
- Não ler perfil nem buscar fornecedor nesta rotina.
- Não conferir plataforma em modo `manual`.

### E273 — Criar a tela de busca de fornecedor nas plataformas
- **Fase:** F16B · **Tipo:** tela
- **Depende de:** E269, E270, E271, E272
- **Contrato:** tela `/fornecedores/busca` e cartão na tela `/fornecedores/listas` (`plano/contrato/telas_2_inteligencia_fornecedores.md`); bordas `marketplace-buscar` e `marketplace-perfil-ler`
- **Arquivos:** `src/paginas/fornecedores/BuscaPlataformas.tsx`, `src/paginas/fornecedores/CartaoPlataforma.tsx`, `src/servicos/marketplace.ts`, `src/paginas/fornecedores/BuscaPlataformas.test.tsx`

**O que fazer**
1. Criar a página com campo de termo, escolha das plataformas (cartões com o nome e a disponibilidade de cada uma), filtros opcionais e botão "Buscar agora".
2. Mostrar, por plataforma, o que aconteceu: quantos itens, quanto tempo, se houve bloqueio, e o endereço aberto para completar à mão quando a leitura não foi possível.
3. Listar os resultados com nome, preço, pedido mínimo, cidade, auditora e selos, com o botão "Ver perfil", que chama a E271 e abre o rascunho.
4. Plataforma em modo `manual` aparece como "Busca manual: abrir no site", com o endereço pronto e copiável: assim o sistema continua útil mesmo sem leitura liberada.
5. Estados de carregando, vazio (com sugestão de termo mais curto), erro por plataforma e recusa por papel. Registrar o histórico das últimas buscas, com o atalho para reabrir.
6. Ligar a página na navegação do módulo de fornecedores e no cartão da tela de listas.

**Detalhes que não podem faltar**
- Nada de prometer tempo exato: mostrar progresso por plataforma conforme chega.
- Nunca bloquear a tela por uma plataforma travada: as demais aparecem.
- Não exibir seletor, nem termo técnico de erro: a mensagem é para quem compra.
- Mostrar, em cada plataforma, o que os termos de uso permitem, vindo de `termos_uso_md`.

**Pronto quando**
- [ ] Teste: com duas plataformas respondendo, a tela mostra dois cartões com contagem.
- [ ] Teste: plataforma em modo `manual` mostra o endereço copiável e nenhum resultado.
- [ ] Teste: plataforma que falha mostra mensagem em português, sem derrubar a lista.
- [ ] Teste: papel leitor não vê o botão "Buscar agora".
- [ ] A rota `/fornecedores/busca` está registrada e aparece no menu de fornecedores.

**Como verificar**
`npm run typecheck`, `npm run lint` e `npm run test` passam; com `npm run dev`, abrir `/fornecedores/busca`, buscar um termo e ver os cartões e o resultado; conferir em `busca_plataforma` que a busca foi gravada.

**Não fazer**
- Não criar fornecedor pela tela: promoção é do fluxo de listas (E190).
- Não usar cor nem componente fora do sistema de desenho já usado nas outras telas.
- Não esconder o aviso de termos de uso.
