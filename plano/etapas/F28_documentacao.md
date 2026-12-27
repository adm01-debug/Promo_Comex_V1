# F28 — Documentação

Objetivo: deixar escrito, dentro do repositório, tudo o que uma pessoa ou um agente de IA precisa para instalar, entender, operar e usar o sistema, no molde do `Promo_Supply_V2`. Precisa existir antes: o sistema construído e testado (F00 a F27). No fim da fase estão prontos: `README.md`, `AGENTS.md`, `CLAUDE.md`, as sete pastas de `docs/` (`agentes`, `arquitetura`, `banco`, `funcoes`, `integracoes`, `operacao`, `usuario`), o guia da primeira importação dentro do sistema e a PR que registra o Comex no manual do ecossistema. Regra da fase: o que deriva do banco ou do código é gerado por script (`scripts/gerar-docs.mjs`) e conferido na integração contínua; texto escrito à mão só explica o porquê e o como. Para conferir a fase inteira: `npm run docs:ci` termina sem diferença, todo comando citado nos documentos existe em `package.json` e nenhum arquivo de `docs/` contém segredo.

Contrato desta fase: `plano/README.md` (seção 5, critério do tipo doc), `plano/00_VISAO_E_ARQUITETURA.md`, todos os arquivos de `plano/contrato/`, `plano/05_MANUAL_DA_IMPORTACAO.md`, `pesquisa/06_riscos_conformidade_glossario.md` (seção 10) e `pesquisa/08_padroes_do_ecossistema.md` (seções 1.9, 7 e 9.9).

### E471 — Escrever o README do sistema e o guia de instalação local
- **Fase:** F28 · **Tipo:** doc
- **Depende de:** E004, E005, E009, E012, E031, E220, E295, E468
- **Contrato:** `plano/00_VISAO_E_ARQUITETURA.md` (seções 1 a 6); `plano/README.md` (seção 5, critério do tipo doc); `plano/contrato/integracoes.md` (seção 6)
- **Arquivos:** `README.md`, `docs/operacao/instalacao_local.md`, `scripts/docs-comandos.test.mjs`

**O que fazer**
1. Reescreva `README.md` sem perder o que já está nele: mantenha a seção que aponta para `HISTORICO.md` e para `dados/fabricas_mochila_made_in_china.csv`, com o título "Estudo que deu origem ao sistema".
2. Seções novas do `README.md`, nesta ordem: o que é o sistema (as quatro perguntas da seção 1 da visão); o que ele não faz (seção 2); módulos (tabela da seção 3); tecnologia (tabela da seção 5); como rodar na máquina (resumo em seis linhas, com ligação para o guia); comandos (tabela); onde está cada coisa (pastas da seção 6); documentação (ligação para cada pasta de `docs/`); regras (segredo nunca, nada é apagado, exportação desligada, PR aberta para o dono no que toca produção).
3. A tabela de comandos é montada lendo `package.json`: `npm run dev`, `npm run build`, `npm run lint`, `npm run typecheck`, `npm run test`, `npm run teste:banco`, `npm run teste:motor`, `npm run e2e`, `npm run gerar:tipos`, `npm run gerar:dominios`, `npm run auditoria:rls`, `npm run verificar:contrato`, `npm run verificar`, mais `supabase start`, `supabase db reset` e `deno test supabase/functions/<nome>`. Não escreva comando que não exista: os comandos `docs:gerar` e `docs:ci` só entram na tabela quando forem criados, na E472.
4. Escreva `docs/operacao/instalacao_local.md`, passo a passo, apontando para o que as etapas anteriores já escreveram (`docs/agentes/pre_requisitos.md` e `docs/agentes/banco_local.md`) em vez de repetir: pré-requisitos com a versão fixada na E004 e na E005 (Node, npm, Docker, Supabase CLI, Deno); clonar; `npm ci`; copiar `.env.example` para `.env.local` e preencher com os valores que `supabase status` mostra; `supabase start`; `supabase db reset`; `npm run gerar:tipos` e `npm run gerar:dominios`; `npm run dev`; entrar com um usuário de desenvolvimento.
5. No guia, acrescente: como servir as funções de borda na máquina e onde fica o arquivo de variáveis delas; como rodar um teste só; como reiniciar o banco do zero; a tabela dos sete usuários de desenvolvimento por papel (e-mail e papel, criados na E031) e como cada pessoa define a própria senha local, sem versionar.
6. Seção "Problemas comuns" do guia: Docker parado; porta ocupada; migração que falha no `supabase db reset`; tipos desatualizados; `pg_cron` sem rodar na máquina; função de borda sem variável.
7. Crie `scripts/docs-comandos.test.mjs`: lê `README.md` e todos os `docs/**/*.md`, extrai cada `npm run <nome>` e falha se o nome não existir em `package.json`.

**Detalhes que não podem faltar**
- Nenhum segredo e nenhuma senha no texto. Os usuários de desenvolvimento nascem com senha aleatória (E031): o guia só repete o roteiro de `docs/agentes/banco_local.md` para definir uma senha local.
- Caminhos completos a partir da raiz do repositório.
- O guia vale para banco local. Nada de instrução para homologação ou produção aqui: isso é a E477 e a fase F29.
- O `ref` do projeto oficial não vai no `README.md`; fica em `AGENTS.md` (E472).
- Deixe claro no `README.md` que merge em `main` é produção e que o executor nunca mescla PR com migração, `.github/`, segredo ou infraestrutura.

**Pronto quando**
- [ ] `README.md` tem as nove seções e mantém a seção do estudo
- [ ] Todo comando citado existe em `package.json` (teste do passo 7 verde)
- [ ] Uma pessoa que nunca viu o projeto segue o guia em máquina limpa e chega à tela de entrada
- [ ] O guia lista os usuários de desenvolvimento sem senha
- [ ] Nenhum arquivo desta etapa contém chave, senha ou `ref` de produção

**Como verificar**
`npm run test -- scripts/docs-comandos.test.mjs` termina verde. Em uma pasta nova, siga `docs/operacao/instalacao_local.md` do começo ao fim: `npm run dev` abre a tela `/entrar` e `npm run verificar` passa. `grep -rniE "senha *[:=]|password *[:=]" README.md docs/operacao/instalacao_local.md` não devolve nada.

**Não fazer**
- Não apagar o conteúdo do estudo do `README.md`.
- Não documentar publicação (E483, E484) nem operação (E477).
- Não repetir o contrato: aponte para `plano/contrato/`.

### E472 — Escrever AGENTS.md, CLAUDE.md e a pasta docs/agentes no molde do Supply
- **Fase:** F28 · **Tipo:** doc
- **Depende de:** E003, E014, E015, E020, E468, E471
- **Contrato:** `pesquisa/08_padroes_do_ecossistema.md` (seções 1.9, 7 e 9.9); `plano/README.md` (seção 3, regras do executor); `plano/contrato/dados_00_convencoes.md` (seção 1, fronteiras)
- **Arquivos:** `AGENTS.md`, `CLAUDE.md`, `docs/agentes/banco.md`, `docs/agentes/deploy.md`, `docs/agentes/github-ci.md`, `docs/agentes/mapa-repo.md`, `docs/agentes/regras-dominio.md`, `docs/agentes/catalogo-e-fornecedores.md`, `docs/agentes/servicos-externos.md`, `docs/agentes/contexto-ia.md`, `scripts/gerar-docs.mjs`, `package.json`, `.github/workflows/main.yml`

**O que fazer**
1. Leia no molde `Promo_Supply_V2:AGENTS.md`, `Promo_Supply_V2:CLAUDE.md` e os oito arquivos de `Promo_Supply_V2:docs/agentes/`. Copie a estrutura e os títulos; o conteúdo é o do Comex.
2. `CLAUDE.md` contém uma linha só: `@AGENTS.md`.
3. `AGENTS.md`, com os títulos do molde: "Onde fica o código nesta máquina (regra do dono)"; "Postura"; "Bugs e funcionalidades"; "Comunicação"; "Fluxo Git"; "Banco"; "Serviços" (com Deploy, Serviços externos, GitHub/CI e Regras de domínio, cada um apontando para o arquivo de `docs/agentes/`); "Catálogo e fornecedores"; "Stack e comandos"; "Contexto gerado". Acrescente o título "Plano de implementação", apontando para `plano/README.md`.
4. O `AGENTS.md` já existe desde a E015, com a seção "Projeto Supabase oficial" (`ref`, região e a regra de conferir o `ref`): mantenha essa seção como está. Em "Banco", aponte para ela e escreva o banco local como lugar de desenvolver, e as regras: `GRANT`, RLS e política na mesma migração; `SECURITY DEFINER` com `search_path` e conferência de quem chama; DDL em produção só por PR aprovada; nada é apagado; exportação desligada.
5. Em "Fluxo Git": as regras 4, 5, 7 e 8 da seção 3 de `plano/README.md`, com o formato de branch e de commit. Em "Postura": as regras 2, 3, 9, 11 e 12.
6. `docs/agentes/`, sem apagar o que já está lá (`pre_requisitos.md` e `banco_local.md`): `banco.md` (padrão de migração, ordem dos blocos, reversão, teste pgTAP, tipos gerados, com ligação para `docs/banco/padrao_de_migracao.md`); `deploy.md` (o que existe hoje; a parte de publicação recebe o texto na E483 e na E484); `github-ci.md` (já criado na E468: revise); `regras-dominio.md` (as regras de negócio que nenhum agente pode quebrar: mover etapa só pela função, travas de pagamento e as duas aprovações de todo pagamento ao exterior (decisão D-14), três camadas de dado externo, parâmetro com vigência, motor puro, quem registra a declaração em cada modalidade); `catalogo-e-fornecedores.md` (de onde vêm produto, NCM e fornecedor nacional e o que o Comex guarda de cada um); `servicos-externos.md` (cada serviço, para que serve e o nome das variáveis); `contexto-ia.md` (o que um agente lê primeiro e em que ordem).
7. Crie `scripts/gerar-docs.mjs`, no mesmo padrão dos geradores que já existem (`scripts/gerar-dicionario.mjs`, com a opção `--conferir`), com o subcomando `mapa-repo`, que percorre as pastas e grava `docs/agentes/mapa-repo.md` (pasta, o que tem, quantos arquivos). Crie em `package.json` os scripts `docs:gerar` (roda todos os subcomandos) e `docs:ci` (roda com `--conferir`: gera em memória e sai com 1 se houver diferença) e acrescente os dois à tabela de comandos do `README.md`.
8. Acrescente `npm run docs:ci` à tarefa `banco` de `.github/workflows/main.yml` e a `npm run verificar`. Crie `scripts/gerar-docs.test.mjs` com um caso por subcomando.

**Detalhes que não podem faltar**
- As etapas E473 a E479 acrescentam subcomandos ao mesmo `scripts/gerar-docs.mjs`. A saída é sempre ordenada e sem data, para a comparação não dar falso alarme.
- Fronteiras do ecossistema, escritas em `AGENTS.md` e em `catalogo-e-fornecedores.md`: quem paga é o Finance; mestre de fornecedor nacional é o Singu; produto e NCM de catálogo são do Gifts; pedido de compra nacional é do Supply; recebimento é do Estoki; frete rodoviário é do Loggi; conversa com terceiros sai pelo Zapp.
- Nome curto do sistema: `comex`. Kit: a cópia em `src/vendor/promo-tarefas/` e os modelos não são editados.
- Só nome de variável; nunca valor.
- O passo 8 mexe em `.github/`: a PR fica aberta para o dono.

**Pronto quando**
- [ ] `CLAUDE.md` tem só `@AGENTS.md`
- [ ] `AGENTS.md` tem os dez títulos do molde, o título do plano e o `ref` oficial
- [ ] Os oito arquivos do molde existem em `docs/agentes/` com o conteúdo do Comex, ao lado dos dois que já existiam
- [ ] `npm run docs:gerar` grava `mapa-repo.md` e `npm run docs:ci` passa
- [ ] As doze regras do executor estão em `AGENTS.md` ou nos arquivos que ele aponta
- [ ] A PR está aberta por causa do arquivo em `.github/`

**Como verificar**
`cat CLAUDE.md` mostra `@AGENTS.md`. `npm run docs:ci` sai com código 0; criar uma pasta nova em `src/features/` e rodar de novo sai com código 1. `grep -c "^## " AGENTS.md` devolve 11 ou mais.

**Não fazer**
- Não copiar do molde regra que fala de fornecedor, tabela ou serviço do Supply.
- Não escrever o valor de nenhum segredo nem endereço de painel com chave.
- Não mesclar a PR.

### E473 — Escrever docs/arquitetura: visão, diagramas e registro de decisões
- **Fase:** F28 · **Tipo:** doc
- **Depende de:** E172, E182, E226, E286, E288, E472
- **Contrato:** `plano/00_VISAO_E_ARQUITETURA.md` (seções 4, 5, 7 e 8); `plano/contrato/integracoes.md` (seção 5); `plano/contrato/dados_04_inteligencia.md` (camadas)
- **Arquivos:** `docs/arquitetura/visao.md`, `docs/arquitetura/diagramas.md`, `docs/arquitetura/decisoes/README.md`, `docs/arquitetura/decisoes/DEC-01.md` a `DEC-13.md`, `docs/arquitetura/decisoes_do_dono.md`

**O que fazer**
1. `visao.md`: parta das seções 1 a 6 de `plano/00_VISAO_E_ARQUITETURA.md` e ajuste ao que foi construído. Onde a execução mudou algo do plano, escreva o que mudou e a PR.
2. `diagramas.md`, em blocos Mermaid, um por assunto: (a) contexto: navegador, Supabase, fontes externas e os outros sistemas da empresa; (b) camadas do dado externo: fonte → `fonte_execucao` → `fonte_item_bruto` → `embarque_registro` → `relacao_comercial`; (c) mudança de etapa: tela → `validar_saida_etapa` → `mover_processo_etapa` → histórico, marcos, checklist, saúde e evento; (d) pagamento: parcela → condição cumprida → travas de `liberar_pagamento` → primeira aprovação → segunda aprovação, de um diretor → câmbio → `registrar_envio_pagamento` → confirmação do fornecedor; (e) troca de conta: `propor_dado_bancario` → gatilho `registrar_alteracao_dado_bancario` → alerta, pagamentos de volta a `a_liberar` e aprovações apagadas → `verificar_dado_bancario` por outra pessoa; (f) evento: função do banco ou gatilho → `eventos_publicar` → `outbox` → `eventos-despachante` → `eventos-inbox` do destino; (g) simulação: tela → `calcular-custo` → motor → `gravar_resultado_simulacao`.
3. `decisoes/`: um arquivo por decisão DEC-01 a DEC-13 da seção 7, com os campos: contexto, opções consideradas, decisão, consequências, como reverter. `README.md` é o índice.
4. `decisoes_do_dono.md`: as quatorze decisões D-01 a D-14 da seção 8, com o que foi decidido, a data (27/12/2026, quando o dono as fechou) e as etapas afetadas. D-12 foi decidida como "simular as três modalidades e escolher depois": a modalidade sai na E497. Se alguma mudou durante a execução, a mudança está em `PROGRESSO.md`: escreva a decisão nova e a PR.
5. Em `visao.md`, uma seção "Diferenças em relação ao molde": banco local, só npm, domínio como texto com restrição, Kanban do processo com `@dnd-kit`.
6. Em `visao.md`, uma seção "Fatos de data": os fatos da seção 9 da visão, com a data da última conferência e o parâmetro do sistema que cada um governa (regime por data em `regime_tributario`, DUIMP como padrão, faixas do Radar).

**Detalhes que não podem faltar**
- Diagrama só usa nome que existe no contrato: tabela, função, função de borda.
- Decisão fechada não dispensa a aprovação do dono em PR com custo, produção ou segredo: escreva isso no topo. Ponto novo que apareça sem decisão fica escrito como pendente; o documento não decide por ele.
- Regra fiscal citada leva a fonte: arquivo e seção de `pesquisa/`.
- O que a pesquisa marca como NÃO VERIFICADO aparece com essa marca (exemplo: o referendo do plenário do STF sobre o início da cobrança de CBS e IBS).
- Sem data de entrega nem promessa de prazo.

**Pronto quando**
- [ ] `visao.md` descreve o sistema construído e lista as diferenças para o plano
- [ ] `diagramas.md` tem os sete diagramas e todos abrem no visualizador do GitHub
- [ ] Existem os treze arquivos `DEC-*.md` e o índice
- [ ] `decisoes_do_dono.md` tem as quatorze linhas, com D-14 como segunda aprovação em todo pagamento ao exterior
- [ ] Nenhum nome de tabela ou função dos diagramas falta no contrato

**Como verificar**
Abra `docs/arquitetura/diagramas.md` na página do repositório: os sete diagramas aparecem desenhados, sem erro de sintaxe. `ls docs/arquitetura/decisoes | wc -l` devolve 14. Confira cinco nomes dos diagramas com `grep -r "<nome>" plano/contrato/`.

**Não fazer**
- Não gravar as decisões na tabela `decisao_registro` aqui (o registro no sistema é a E500).
- Não desenhar diagrama de tabelas (E474).
- Não alterar `plano/00_VISAO_E_ARQUITETURA.md`: o plano fica como foi aprovado.

### E474 — Gerar docs/banco: dicionário de dados, diagrama e matriz de permissões
- **Fase:** F28 · **Tipo:** doc
- **Depende de:** E025, E040, E196, E197, E205, E206, E472
- **Contrato:** todos os arquivos `plano/contrato/dados_*.md`; `plano/contrato/permissoes.md`; `plano/contrato/fks_tardias.md`
- **Arquivos:** `scripts/gerar-docs.mjs` (subcomando `banco`), `docs/banco/dicionario.md`, `docs/banco/matriz_de_permissoes.md`, `docs/banco/banco_real.md`, `docs/banco/politicas_do_banco.md`, `docs/banco/diagrama.md`, `docs/banco/visoes.md`, `docs/banco/README.md`

**O que fazer**
1. Regenere os dois documentos que saem do contrato, com os scripts que já existem: `node scripts/gerar-dicionario.mjs` (E040, grava `docs/banco/dicionario.md`) e `node scripts/gerar-matriz-permissoes.mjs` (E025, grava `docs/banco/matriz_de_permissoes.md`). Não mude esses scripts.
2. Acrescente a `scripts/gerar-docs.mjs` o subcomando `banco`, que lê o banco local (`information_schema`, `pg_catalog`, `pg_policies`) depois de `supabase db reset` e grava os quatro documentos dos passos 3 a 6.
3. `banco_real.md`, o retrato do banco: um bloco por tabela de `public`, na ordem dos arquivos do contrato, com comentário da tabela; colunas com tipo, obrigatoriedade, padrão e comentário; chaves estrangeiras; restrições únicas e `CHECK`; índices; gatilhos; se tem `tenant_id`; se é do molde, do kit ou do Comex. No fim, a lista "contrato contra banco": coluna que o contrato pede e o banco não tem, e coluna que o banco tem e o contrato não pede.
4. `politicas_do_banco.md`, gerado de `pg_policies` e de `docs/banco/matriz_de_permissoes.json` (E197): por tabela, o grupo G01 a G26, as políticas com comando e papéis, se há a política restritiva de empresa e a coluna "confere com o grupo".
5. `diagrama.md`: um diagrama Mermaid de entidades por arquivo do contrato (base e transversais, referência, empresas e produtos, inteligência, fornecedores e compra, processo, logística, aduana, financeiro, conhecimento), só com as chaves estrangeiras; e um diagrama geral só com as tabelas centrais: `processo_importacao`, `pedido_exterior`, `embarque`, `declaracao_importacao`, `pagamento_exterior`, `fornecedor_exterior`, `importador_nacional`, `embarque_registro`, `relacao_comercial`, `simulacao_custo`.
6. `visoes.md`: as 28 visões, com as colunas de cada uma, as tabelas de origem e se `security_invoker` está ligado. Só `vw_fonte_saude` e `vw_ncm_atributos` têm dono; o documento diz por quê.
7. `README.md` da pasta: o que cada arquivo responde, qual script gera cada um e como regenerar; índice dos documentos que as etapas anteriores já gravaram (`padrao_de_migracao.md`, `dado_sensivel.md`, `tabelas_auditadas.md`, `realtime.md`, `testes_de_banco.md`, `assessores_supabase.md`); e a lista das tabelas sensíveis (dados bancários, auditoria, infraestrutura).
8. Inclua os dois scripts do passo 1, com `--conferir`, em `npm run docs:ci`.

**Detalhes que não podem faltar**
- O gerador só lê e só fala com o banco local. Ele aborta se o endereço do banco não for local.
- Saída ordenada por nome e sem data nem identificador que mude a cada execução.
- A coluna `fornecedor_dado_bancario.conta` aparece marcada como cifrada; as tabelas do grupo G13 aparecem marcadas como infraestrutura, sem política.
- Tabela do contrato sem comentário, ou coluna sem comentário em português, é defeito da etapa que criou a tabela: liste em "Achados".
- Linha da lista "contrato contra banco" e linha de política com "confere com o grupo" igual a "não" são defeitos: liste em "Achados" com a tabela e a etapa dona; não altere tabela nem política nesta etapa.
- Contagem esperada: 187 tabelas do contrato (160 com grupo e 27 de origem, como a E025 conta), mais as auxiliares do molde e do kit, mostradas à parte.

**Pronto quando**
- [ ] `docs/banco/dicionario.md` e `docs/banco/matriz_de_permissoes.md` estão em dia (`--conferir` sai com 0)
- [ ] `npm run docs:gerar` grava os quatro documentos novos e `npm run docs:ci` passa
- [ ] `banco_real.md` tem as 187 tabelas do contrato, todas com comentário, e a lista "contrato contra banco" está vazia ou em "Achados"
- [ ] O diagrama tem dez blocos por assunto e o geral, e todos abrem no GitHub
- [ ] `politicas_do_banco.md` mostra, para cada tabela, o grupo e se confere
- [ ] `visoes.md` lista as 28 visões
- [ ] Rodar o gerador duas vezes não muda nenhum byte

**Como verificar**
`supabase db reset && npm run docs:gerar && git status --short docs/banco` não mostra mudança na segunda execução. `node scripts/gerar-dicionario.mjs --conferir; node scripts/gerar-matriz-permissoes.mjs --conferir` saem com 0. `grep -c "^### " docs/banco/banco_real.md` devolve 187 ou mais. `grep -c "confere com o grupo: não" docs/banco/politicas_do_banco.md` devolve 0, ou os casos estão em "Achados".

**Não fazer**
- Não editar os arquivos gerados à mão.
- Não rodar o gerador contra homologação ou produção.
- Não corrigir tabela, política ou comentário aqui: relate.

### E475 — Escrever docs/funcoes: referência das funções de borda e das funções do banco
- **Fase:** F28 · **Tipo:** doc
- **Depende de:** E196, E228, E234, E284, E294, E459, E474
- **Contrato:** `plano/contrato/integracoes.md` (seções 1, 2 e 3); `plano/contrato/dados_11_visoes_e_funcoes.md` (seção Funções)
- **Arquivos:** `scripts/gerar-docs.mjs` (subcomando `funcoes`), `docs/funcoes/funcoes_de_borda.md`, `docs/funcoes/funcoes_do_banco.md`, `docs/funcoes/matriz_borda_tabela.md`, `docs/funcoes/erros.md`, `docs/funcoes/exemplos.md`, `docs/funcoes/README.md`

**O que fazer**
1. Acrescente a `scripts/gerar-docs.mjs` o subcomando `funcoes`.
2. `funcoes_de_borda.md`, um bloco por função das 57, gerado: descrição (primeira frase do bloco do contrato); como autentica (lido de `supabase/config.toml` e do contrato: usuário, rotina, webhook, link público ou barramento); entrada e saída (lidas do zod de `schema.ts`); tabelas em que grava; variáveis que lê (busca por `Deno.env.get`); agenda, quando é rotina; se vem do kit.
3. `funcoes_do_banco.md`, um bloco por função de banco do contrato, gerado de `pg_proc`: assinatura; se é `SECURITY DEFINER`; quem tem `EXECUTE`; comentário; códigos de erro `CX` que levanta (busca nas migrações); se é rotina (nome começado por `rotina_`).
4. `matriz_borda_tabela.md`, no molde de `Promo_Supply_V2:docs/mapa/MATRIZ_EDGE_TABELA.md`: linhas são funções de borda, colunas são tabelas, célula diz lê ou grava.
5. `erros.md`: todos os códigos `CX` com a mensagem e a função que levanta, e os códigos de erro das funções de borda com o status HTTP.
6. `exemplos.md`, escrito à mão: como chamar, com corpo de exemplo e resposta, as seis mais usadas: `criar_processo`, `mover_processo_etapa`, `liberar_pagamento`, `resolver_entidade`, a função de borda `calcular-custo` e a função de borda `importar-arquivo-embarques`. Para cada uma: quem pode chamar, o que grava, que atividade e que evento dispara, os erros mais comuns. Em `mover_processo_etapa`, mostre a recusa `CX021` (`de_etapa_id` diferente da etapa atual); em `liberar_pagamento`, as duas chamadas, por pessoas diferentes, e o que cada uma devolve; em `calcular-custo`, com e sem `salvar`.
7. `README.md` da pasta: regras de toda função de borda (seção 1 do contrato), em lista curta, e como regenerar.

**Detalhes que não podem faltar**
- Os exemplos usam dados fictícios; nenhum token, nenhuma chave, nenhum identificador de produção.
- Função de borda sem `schema.ts` legível ou função de banco sem comentário é defeito da etapa dona: liste em "Achados".
- Diferença entre a coluna "Grava" do contrato e o que o código grava aparece no documento, na linha da função, e vai para "Achados".
- As quatro funções do kit entram com a marca "do kit, não editar".
- A lista de variáveis de cada função usa só nomes da seção 6 de `integracoes.md`.
- Contagem esperada: as funções de borda (57) e as de banco que `python3 plano/ferramentas/validar_plano.py` imprime na linha `contrato:`; não escreva os números no gerador. Função a mais aparece em lista separada, "fora do contrato".

**Pronto quando**
- [ ] Os dois arquivos de referência são gerados e têm um bloco por função do contrato, com a mesma contagem de `validar_plano.py`
- [ ] A matriz função por tabela é gerada
- [ ] `erros.md` lista todos os códigos `CX` que existem nas migrações
- [ ] `exemplos.md` tem as seis chamadas, todas testadas no banco local
- [ ] `npm run docs:ci` passa

**Como verificar**
`npm run docs:gerar && npm run docs:ci` sai com código 0. `grep -c "^### " docs/funcoes/funcoes_de_borda.md` devolve 57 e o mesmo comando em `funcoes_do_banco.md` devolve o número de funções que `validar_plano.py` imprime, ou mais. Copie um exemplo de `exemplos.md` e rode contra o banco local: a resposta é a descrita.

**Não fazer**
- Não documentar endereço e campo de fonte externa aqui (E476).
- Não descrever comportamento que o código não tem.
- Não editar os arquivos gerados à mão.

### E476 — Escrever docs/integracoes: fontes, webhooks, eventos e variáveis de ambiente
- **Fase:** F28 · **Tipo:** doc
- **Depende de:** E012, E250, E262, E285, E287, E288, E290, E294, E460, E475
- **Contrato:** `plano/contrato/integracoes.md` (seções 2.2, 2.3, 4, 5 e 6); tabela `fonte_dados` (`plano/contrato/dados_04_inteligencia.md`); `pesquisa/07_fontes_gratuitas_e_apis.md` (seção 10)
- **Arquivos:** `scripts/gerar-docs.mjs` (subcomando `integracoes`), `docs/integracoes/fontes.md`, `docs/integracoes/webhooks.md`, `docs/integracoes/eventos.md`, `docs/integracoes/ecossistema.md`, `docs/integracoes/variaveis_de_ambiente.md`, `docs/integracoes/README.md`

**O que fazer**
1. Acrescente a `scripts/gerar-docs.mjs` o subcomando `integracoes`.
2. `fontes.md`, gerado da carga de `fonte_dados` (E250): código, nome, categoria, tipo, se é paga, agenda, nome da variável do segredo, teto mensal, cobertura e limites, endereço da documentação. Três listas: conectores ativos por padrão, conectores desligados por padrão (pagos e opcionais) e fontes de consulta manual com link. Para cada conector, a seção da pesquisa de onde saíram endereço e campos.
3. `webhooks.md`, escrito à mão, com as quatro rotas da seção 4 (`webhook-logcomex`, `webhook-rastreio`, `webhook-portal-unico`, `eventos-inbox`): endereço no formato `https://<ref>.supabase.co/functions/v1/<nome>`; como a origem é conferida; como a entrega repetida é tratada; o que cadastrar do lado do provedor; como testar com a gravação da E460.
4. `eventos.md`: os três níveis de integração (seção 5.1) e em qual o sistema está; os tipos que o Comex reutiliza (5.2) e o que faz ao receber cada um; os 11 tipos novos propostos (5.3), entre eles `pagamento_exterior.suspenso` e `importacao.cancelada`, com chave de negócio, destino, quem publica (função do banco ou gatilho) e a situação da PR no kit (E285); um envelope de exemplo por tipo, com dados fictícios; como cadastrar destino e provar a rota.
5. `ecossistema.md`: o índice da integração, com um bloco por sistema (Finance, Gifts, Singu, Estoki, Supply, Loggi, Zapp, Departamento Pessoal): o que o Comex guarda dele (a chave), o que lê, o que envia, a decisão do dono que governa (D-03 a D-07, fechadas), se está ligado, e a ligação para o documento que a F18 já gravou (`docs/integracoes/finance.md`, `gifts.md`, `singu.md`, `estoki.md`, `supply.md`, `loggi.md`, `zapp.md`, `tarefas.md`, `rotas.md` e `kit_promo_tarefas.md`). Revise esses documentos contra o código e corrija o que mudou.
6. `variaveis_de_ambiente.md`, gerado de `.env.example` e do código: nome; para que serve; obrigatória ou não; pública (`VITE_`) ou de servidor; quais funções leem. `DADOS_BANCARIOS_CHAVE` e `LINK_PUBLICO_PEPPER` não estão em `.env.example` nem no código: entram em um bloco separado, "segredos do cofre do banco", com as funções do banco que os leem (E029). A coluna "onde é gravada em cada ambiente" fica para a E481.
7. Acrescente ao teste de documentos da E471 a conferência: todo nome lido por `Deno.env.get` e por `import.meta.env` no código está em `.env.example` e em `variaveis_de_ambiente.md`. A conferência de `.env.example` contra o contrato continua em `scripts/validar-ambiente.mjs` (E012).

**Detalhes que não podem faltar**
- Nunca o valor de uma variável; só o nome e se é obrigatória.
- O que a pesquisa marca como NÃO VERIFICADO aparece assim no documento: a assinatura do webhook da Logcomex; o campo de exportador na importação marítima da Logcomex; a existência de exportação de arquivo e o formato no 52wmb.
- Fonte sem variável configurada aparece no sistema como "não configurada" e o resto funciona: escreva essa regra em `fontes.md`.
- As chaves de `importacao.etapa_alterada`, `importacao.chegada_prevista`, `pagamento_exterior.solicitado` e `pagamento_exterior.suspenso` levam `{sequencia}` (`plano/contrato/integracoes.md`, seção 5.3): explique o que é a sequência e que quem recebe ignora a que chega atrasada.
- `mover_processo_etapa` e `fechar_processo` publicam os próprios eventos: nenhum gatilho repete esses tipos. Dois publicadores para o mesmo tipo no código é defeito: "Achados".
- Tipo de evento novo só existe depois da PR aprovada no kit: enquanto a PR estiver aberta, o documento diz "proposto".
- O sistema funciona completo no nível 0; diga em `ecossistema.md` o que muda na rotina do time em cada nível.
- Endereço de outro sistema não é escrito no código fora de `_shared/promo-tarefas/`; o documento só mostra o formato.

**Pronto quando**
- [ ] `fontes.md` lista todas as linhas de `fonte_dados`, nas três listas
- [ ] `webhooks.md` cobre as quatro rotas
- [ ] `eventos.md` tem os tipos reutilizados, os 11 tipos propostos e um exemplo de cada
- [ ] `ecossistema.md` tem os oito sistemas com a decisão do dono de cada um
- [ ] `variaveis_de_ambiente.md` tem todos os nomes da seção 6 e nenhum valor
- [ ] `npm run docs:ci` passa

**Como verificar**
`npm run docs:gerar && npm run docs:ci` sai com código 0. Consulta: `select count(*) from fonte_dados;` devolve o mesmo número de linhas de `fontes.md`. `npm run test -- scripts/docs-comandos.test.mjs` termina verde com a conferência de variáveis.

**Não fazer**
- Não cadastrar destino nem ligar rota (E287).
- Não dizer onde cada segredo é gravado (E481).
- Não copiar a pesquisa inteira: aponte para o arquivo e a seção.

### E477 — Escrever docs/operacao: rotinas, alertas, reprocessamento e restauração
- **Fase:** F28 · **Tipo:** doc
- **Depende de:** E028, E191, E192, E217, E228, E261, E266, E267, E268, E294, E454, E476
- **Contrato:** `plano/contrato/integracoes.md` (seção 3, rotinas agendadas); `plano/05_MANUAL_DA_IMPORTACAO.md` (seção 5, regras de alerta); `pesquisa/08_padroes_do_ecossistema.md` (seções 3.2 e 6)
- **Arquivos:** `scripts/gerar-docs.mjs` (subcomando `operacao`), `docs/operacao/rotinas.md`, `docs/operacao/alertas.md`, `docs/operacao/reprocessamento.md`, `docs/operacao/restauracao.md`, `docs/operacao/incidentes.md`, `docs/operacao/README.md`

**O que fazer**
1. Acrescente a `scripts/gerar-docs.mjs` o subcomando `operacao`.
2. `rotinas.md`, gerado do agendamento do banco local e da seção 3 do contrato: todas as rotinas da seção 3 (24 nomes; `fonte-bcb-ptax` tem dois horários), com frequência, o que faz, se é função de borda ou do banco, o nome do batimento em `cron_heartbeats`, quanto tempo sem batimento vira alerta e o que fazer quando parar. Acrescente as rotinas do kit que estiverem agendadas.
3. `alertas.md`, em duas partes. Alertas de negócio: as 49 regras do manual (seção 5), geradas de `regra_alerta` (o `codigo` é único por empresa), com quando dispara, padrão, severidade, canais e a orientação. Alertas de sistema (`system_alerts`): para cada tipo que o sistema grava (rotina sem batimento, fonte falhando, fila de eventos parada, evento sem tratador, teto de fonte ou de IA atingido), a causa provável, a consulta SQL de diagnóstico e a ação.
4. `reprocessamento.md`, um roteiro por caso: rodar uma fonte de novo; reprocessar itens brutos com erro; desfazer uma importação de arquivo; refazer a consolidação de um importador (`consolidar_relacoes_comerciais`); desfazer uma resolução de nome (`desfazer_resolucao`); reenviar evento que esgotou as tentativas (`reenviar_evento`, pela tela `/config/integracoes`, só administrador); republicar evento que ficou sem destino; tratar de novo um evento recebido com erro; recalcular a saúde dos processos (`rotina_fechar_dia`); gerar de novo um PDF.
5. `restauracao.md`: o procedimento de restaurar o banco em projeto de teste, com os cuidados de "Detalhes". Os tempos medidos e a evidência entram na E485.
6. `incidentes.md`: o que fazer em cada caso: sistema fora do ar; suspeita de segredo exposto; alerta de conta bancária alterada sem que ninguém da empresa tenha alterado (os pagamentos não enviados já voltaram a `a_liberar`; não verificar a conta, desativá-la com motivo em `/fornecedores/:id` e falar com o fornecedor por número já conhecido); fonte cobrando acima do esperado; link público usado por quem não devia. Para cada um: como conter (desligar a fonte em `fonte_dados`, revogar o link, pôr em `false` as chaves `link_publico_processo_ativo` e `link_publico_despesa_ativo` de `configuracao_sistema`, desativar o destino de eventos), quem avisar e o que registrar.
7. `README.md` da pasta: índice de todos os documentos de `docs/operacao/`, inclusive os que as etapas anteriores já gravaram (`projeto_supabase.md`, `cofre_de_segredos.md`, `auth_e_storage.md`, `instalacao_local.md`, `limites_de_qualidade.md`, `revisao_de_seguranca.md`), e a regra de que toda ação em produção confere o `ref`, é feita pela tela ou por PR aprovada, e fica registrada.

**Detalhes que não podem faltar**
- Cuidados da restauração, escritos em destaque: a cópia restaurada traz os agendamentos e os destinos de eventos de produção; antes de qualquer outra coisa, desative os agendamentos e os destinos na cópia, para ela não enviar aviso, e-mail nem evento de verdade; `DADOS_BANCARIOS_CHAVE` e `LINK_PUBLICO_PEPPER` ficam no cofre do banco (Vault), não nas funções de borda; a conta bancária dos fornecedores só abre com a mesma `DADOS_BANCARIOS_CHAVE`, da qual o dono guarda cópia fora do sistema; nunca restaurar por cima de produção sem ordem escrita do dono.
- Nada de negócio é apagado: nenhum roteiro manda apagar linha. Reprocessar marca de novo e refaz; cancelar leva motivo. As duas exceções do contrato são feitas só por função: desfazer importação de arquivo (tira as linhas derivadas; o arquivo fica) e `rotina_limpar_infra` (infraestrutura com mais de 180 dias).
- Cada consulta SQL dos roteiros é só de leitura. O que grava é feito por função do contrato ou pela tela.
- Nenhum segredo; nenhum endereço com chave.
- Os valores de frequência e de limiar vêm do banco e do contrato; não escreva número de cabeça.

**Pronto quando**
- [ ] `rotinas.md` lista todas as rotinas da seção 3 do contrato e é gerado
- [ ] `alertas.md` lista as 49 regras e os tipos de alerta de sistema
- [ ] `reprocessamento.md` tem os dez roteiros, cada um testado no banco local
- [ ] `restauracao.md` tem o procedimento com os cuidados
- [ ] `incidentes.md` tem os cinco casos
- [ ] `npm run docs:ci` passa

**Como verificar**
`npm run docs:gerar && npm run docs:ci` sai com código 0. `grep -c "^| " docs/operacao/rotinas.md` mostra ao menos 24 linhas de rotina. Execute no banco local dois roteiros de `reprocessamento.md` à escolha e confira o resultado descrito.

**Não fazer**
- Não executar nada em produção para escrever o documento.
- Não criar rotina, função ou alerta novo.
- Não provar a restauração aqui (E485).

### E478 — Escrever o manual do usuário por papel
- **Fase:** F28 · **Tipo:** doc
- **Depende de:** E301, E302, E456, E462, E463, E464, E466, E477
- **Contrato:** `plano/contrato/permissoes.md`; os três arquivos `plano/contrato/telas_*.md`; `plano/contrato/dados_00_convencoes.md` (seção 5, tabela de papéis)
- **Arquivos:** `scripts/gerar-docs.mjs` (subcomando `usuario`), `docs/usuario/README.md`, `docs/usuario/rotas_por_papel.md`, `docs/usuario/administrador.md`, `docs/usuario/diretor.md`, `docs/usuario/coordenador.md`, `docs/usuario/comprador.md`, `docs/usuario/financeiro.md`, `docs/usuario/assistente.md`, `docs/usuario/leitor.md`, `docs/usuario/externos.md`, `docs/usuario/img/`, `e2e/capturas.spec.ts`

**O que fazer**
1. Acrescente a `scripts/gerar-docs.mjs` o subcomando `usuario`, que lê `src/routes/papeisPorRota.ts` e o menu e grava `rotas_por_papel.md`: rota, nome da tela, módulo e quais papéis entram.
2. Escreva um arquivo por papel, com a mesma estrutura: para que serve o seu papel; o que você vê no menu; o seu dia (as três telas que abre primeiro: `/`, `/pendencias`, `/excecoes`); tarefas passo a passo, com a rota de cada uma; o que você não pode fazer e a quem pedir; perguntas comuns.
3. Tarefas por papel. Comprador: cadastrar importador e ver de quem ele compra; importar arquivo de embarques; resolver nomes; cadastrar fornecedor e evidências; fazer cotação e comparar; abrir processo; mover cartão; acompanhar produção; cadastrar embarque e rastreio; conferir documentos. Comprador e coordenador também propõem conta bancária, sem ler a conta de volta. Financeiro: propor e verificar conta bancária; agenda de pagamentos; dar a primeira aprovação e registrar o envio; câmbio; numerário e prestação de contas; despesas; custos e fechamento; Radar. Coordenador: forçar etapa com justificativa; exceções; configurar Kanban, alertas e listas; fontes. Diretor: painel; dar a segunda aprovação de todo pagamento ao exterior; registrar exceção de titular, com motivo; comparar cenários e registrar decisão; auditoria. Administrador: usuários e papéis; parâmetros fiscais com base legal; parâmetros do sistema; integrações; exceção de exportação. Assistente: lançar documentos, andamento de produção, ocorrências e recebimento. Leitor: consultar, sem pagamentos, câmbio, custos nem simulações.
4. `externos.md`: o que o fornecedor vê no link de cotação e no link de pedido, e o que o despachante e o agente veem nos links de processo e de despesa; como gerar, enviar e revogar um link; que os links de processo e de despesa nascem desligados (D-08) e, desligados, mostram o mesmo aviso de link inválido; o que nunca aparece neles.
5. `README.md`: índice por papel, glossário mínimo (processo, etapa, marco, fonte) com ligação para a tela `/conhecimento/glossario`, e a tabela "quem faz o quê" resumida de `permissoes.md`.
6. Crie `e2e/capturas.spec.ts`, que roda só quando chamado pelo nome: com os dados fictícios das jornadas E462 a E466, tira a imagem das telas citadas nos manuais e grava em `docs/usuario/img/`.

**Detalhes que não podem faltar**
- Linguagem de quem nunca importou: frase curta, sem sigla sem explicação; a primeira ocorrência de cada termo aponta para o glossário.
- Regras que todo manual repete: nada é apagado, cancelar pede motivo; exportar é desligado e só aparece para quem tem exceção dada pelo dono; o cálculo do simulador é estimativa e o valor devido é o da declaração; decisão fiscal se confirma com o despachante e com o contador.
- Manual do financeiro: verificar a conta é feito por pessoa diferente de quem cadastrou, por outro canal (chamada de vídeo, documento carimbado ou ligação para número conhecido); toda troca de conta trava os pagamentos ainda não enviados até nova verificação e apaga as aprovações já dadas. Todo pagamento ao exterior, de qualquer valor, tem duas aprovações: a segunda é de um diretor que não deu a primeira.
- No começo, o pagamento é lançado à mão no Finance depois das duas aprovações (decisão D-03): o manual do financeiro mostra o passo a passo e onde anexar o comprovante.
- Preço de compra: todo papel com acesso ao Comex consegue ler preço e valor da mercadoria do processo e do pedido (decisão D-13). Os manuais de assistente e de leitor não prometem que esse valor é secreto; o que eles não leem são pagamentos, câmbio, custos, simulações e dados bancários.
- Manual do comprador: os limites dos dados de inteligência (carga aérea fora, nome que pode ser de trading ou de agente de carga, valor muitas vezes estimado).
- Imagens só com dado fictício. Nenhuma imagem de produção.
- O que o papel não alcança é escrito pelo grupo de `permissoes.md`, não por suposição.

**Pronto quando**
- [ ] Existem os sete manuais por papel, `externos.md`, `README.md` e `rotas_por_papel.md`
- [ ] Cada tarefa de cada manual cita a rota e foi seguida no sistema com o usuário daquele papel
- [ ] `rotas_por_papel.md` é gerado e `npm run docs:ci` passa
- [ ] As imagens são geradas pelo teste de capturas e mostram só dado fictício
- [ ] Nenhuma tarefa de um manual esbarra em tela que o papel não abre

**Como verificar**
`npm run docs:gerar && npm run docs:ci` sai com código 0. `npm run e2e -- e2e/capturas.spec.ts` grava as imagens. Entre no banco local com o usuário `leitor` e siga `docs/usuario/leitor.md`: todas as rotas abrem e nenhum cartão de pagamento, câmbio, custo ou simulação aparece.

**Não fazer**
- Não escrever o guia da primeira importação aqui (E479).
- Não descrever função que o papel não tem.
- Não incluir as imagens de capturas na execução padrão de `npm run e2e`.

### E479 — Escrever o guia da primeira importação
- **Fase:** F28 · **Tipo:** doc
- **Depende de:** E160, E161, E216, E217, E218, E219, E435, E436, E472, E478
- **Contrato:** `pesquisa/06_riscos_conformidade_glossario.md` (seção 10, lista mestra da primeira importação, 23 passos); `plano/05_MANUAL_DA_IMPORTACAO.md` (seções 1, 2, 3 e 6); tabelas `conhecimento_artigo` (`plano/contrato/dados_10_conhecimento_riscos.md`), `verificacao_modelo` e `verificacao_modelo_item` (`plano/contrato/dados_05_sourcing.md`); tela `/conhecimento` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`)
- **Arquivos:** `supabase/seeds/e479_guia_primeira_importacao.sql`, `supabase/tests/carga_e479.test.sql`, `scripts/gerar-docs.mjs` (subcomando `guia`), `docs/usuario/guia_primeira_importacao.md`

**O que fazer**
1. A E218 já carregou o artigo `primeira-importacao`, com os 23 passos em um texto só, e a E219 carregou o modelo de lista de verificação de finalidade `primeira_importacao`, com 23 itens. Esta etapa abre cada passo em um artigo próprio e liga tudo.
2. Crie `supabase/seeds/e479_guia_primeira_importacao.sql`, no mesmo padrão das cargas da F13 (repetível, com bloco de prova). O nome faz a carga rodar depois das cargas `e218` e `e219`.
3. Um artigo por passo em `conhecimento_artigo`: `slug = 'primeira-importacao-passo-NN'` (NN de 01 a 23), `categoria = 'guia'`, `ordem` igual ao número do passo, `etapa_codigo` pela tabela de "Detalhes", `tags` com `primeira-importacao`, `fontes` apontando para a seção 10 da pesquisa 06 e para a seção do manual. Use `ON CONFLICT (slug) DO UPDATE`, para a carga poder corrigir o texto.
4. Corpo de cada artigo, nesta ordem: o que fazer (o título do passo, como está na pesquisa); quem faz; o que precisa estar pronto antes do passo seguinte; onde fazer no sistema (as rotas da tabela de "Detalhes", como ligações); o que muda por modalidade; riscos ligados (títulos de `risco_catalogo`); o que está "a conferir"; o aviso final do manual.
5. Atualize o artigo `primeira-importacao`: o corpo passa a ser a abertura (as três decisões antes de comprar, com ligação para os artigos `decisao-modalidade`, `decisao-porto-e-estado` e `decisao-produto-piloto` da E218) e o índice dos 23 passos, cada um ligado ao seu artigo.
6. Atualize o modelo `primeira_importacao`: o `ajuda_md` de cada um dos 23 itens de `verificacao_modelo_item` passa a apontar para o artigo do passo de mesma ordem. Não mude a ordem nem a quantidade.
7. Crie `supabase/tests/carga_e479.test.sql`: existem 24 artigos com o prefixo `primeira-importacao`; os 23 de passo têm `ordem` de 1 a 23 sem repetir; o modelo tem 23 itens, todos com `ajuda_md`; cada `etapa_codigo` preenchido existe em `kanban_etapa`; rodar a carga duas vezes mantém as contagens.
8. Acrescente a `scripts/gerar-docs.mjs` o subcomando `guia`, que lê os 24 artigos do banco local e gera `docs/usuario/guia_primeira_importacao.md`.
9. Abra `/conhecimento` e confira que a `TrilhaPrimeiraImportacao` mostra os 23 passos na ordem e abre o artigo de cada um.

**Detalhes que não podem faltar**
- Passo, onde fazer no sistema e etapa do Kanban:
  1. Decidir o modelo: `/simulador/comparar/:id`, `/conhecimento/decisoes`, `/cadastros/empresas`. Antes do processo.
  2. Habilitar no Radar: `/cadastros/empresas`, `/financeiro/radar`. Antes do processo.
  3. Contratar despachante, agente de carga e banco ou corretora: `/cadastros/parceiros`, `/cadastros/tradings`. Antes do processo.
  4. Escolher os SKUs-piloto: `/cadastros/produtos`, `/planejamento`. Antes do processo.
  5. Enquadrar cada SKU: `/ferramentas/ncm`, `/cadastros/produtos/:id`. `planejamento`.
  6. Simular o custo posto: `/simulador/nova`, `/simulador/:id`. `planejamento`.
  7. Buscar e verificar fornecedores: `/fornecedores/listas`, `/fornecedores/:id`, `/inteligencia/exportadores`. `cotacao`.
  8. Pedir amostras e cotações: `/cotacoes/nova`, `/cotacoes/:id`, `/amostras`. `cotacao`.
  9. Certificar ou homologar, se exigido: `/cadastros/produtos/:id`. `pedido`.
  10. Cadastrar no Catálogo de Produtos e pedir LPCO: `/cadastros/produtos/:id`, `/processos/:id/aduana`. `pedido`.
  11. Fechar contrato, pedido e arte de rótulo: `/contratos`, `/pedidos/:id`, `/processos/:id/pedidos`. `pedido`.
  12. Fechar o câmbio do sinal: `/fornecedores/:id`, `/financeiro/pagamentos`, `/financeiro/cambio`. `sinal`. O artigo diz que a conta é verificada por outra pessoa e que o pagamento tem duas aprovações, a segunda de um diretor.
  13. Acompanhar a produção: `/processos/:id/pedidos`, `/publico/pedido/:token`. `producao`.
  14. Inspecionar antes do embarque: `/inspecoes/:id`, `/ferramentas/aql`. `inspecao`.
  15. Reservar frete e seguro: `/processos/:id/embarque`. `embarque`.
  16. Conferir rascunhos de invoice, packing list e BL: `/processos/:id/documentos`, `/processos/:id/embarque`. `embarque`.
  17. Pagar o saldo: `/financeiro/pagamentos`. `transito`.
  18. Embarque e trânsito: `/embarques`, `/processos/mapa`, `/conteineres`. `transito`.
  19. Registrar a DUIMP e pagar tributos: `/financeiro/numerarios`, `/processos/:id/aduana`. `despacho`.
  20. Parametrização, conferência e desembaraço: `/processos/:id/aduana`. `despacho`.
  21. Retirar, emitir a nota de entrada e transportar: `/processos/:id/aduana`, `/conteineres`. `liberacao`.
  22. Receber e conferir: `/recebimentos/:id`. `recebimento`.
  23. Fechar o processo: `/processos/:id/custos`, `/conhecimento/licoes`. `encerramento`.
- Título, quem faz e o que precisa estar pronto são copiados da pesquisa, sem mudar o sentido. Nenhum passo, prazo ou custo novo.
- Todo artigo termina com o aviso do manual: antes de decidir com dinheiro, confirmar com o despachante e com o contador.
- Os passos 9 e 10 levam os pontos NÃO VERIFICADOS da pesquisa 06 (LPCO de têxteis, de garrafas e de itens de madeira; ato técnico da Anatel para alguns eletrônicos) como "a conferir", nunca como regra.
- O passo 6 avisa que a data de referência escolhe o regime tributário e que a cobrança de CBS e IBS começa em 01/03/2027, ainda sujeita à apreciação do plenário do STF.
- O que muda por modalidade (seção 3 do manual): em conta e ordem e em encomenda, os passos 19 a 21 são executados pela trading; na encomenda, os passos 12 e 17 são pagamento à trading, sem câmbio da empresa.
- A carga é de conhecimento, não de dado real: entra em `supabase/seeds/` e vai para produção com as demais cargas de referência, na E490.

**Pronto quando**
- [ ] Existem 24 artigos de categoria `guia` com o prefixo `primeira-importacao`
- [ ] Cada artigo de passo tem as oito partes do passo 4 e as rotas da tabela
- [ ] O modelo `primeira_importacao` tem 23 itens, cada um apontando para o artigo
- [ ] O teste `carga_e479.test.sql` passa e a carga roda duas vezes sem duplicar
- [ ] A trilha da tela `/conhecimento` mostra os 23 passos e abre cada artigo
- [ ] `docs/usuario/guia_primeira_importacao.md` é gerado e `npm run docs:ci` passa

**Como verificar**
`supabase db reset && npm run teste:banco` mostra `carga_e479` verde. Consulta: `select count(*) from conhecimento_artigo where slug like 'primeira-importacao%';` devolve 24. `grep -o "/[a-z-]*\(/[a-z:_-]*\)*" docs/usuario/guia_primeira_importacao.md | sort -u` só lista rotas que existem em `plano/contrato/telas_*.md`. Na tela `/conhecimento`, clique nos passos 1, 12 e 23 da trilha e confira que as rotas citadas abrem.

**Não fazer**
- Não inventar passo, prazo ou custo: o que não está na pesquisa não entra.
- Não criar tela nem componente; a trilha é a da E435.
- Não transformar item "a conferir" em regra.

### E480 — Registrar o Comex no manual do ecossistema (PR no Promo_Ecossistema)
- **Fase:** F28 · **Tipo:** doc
- **Depende de:** E285, E287, E473, E476
- **Contrato:** `pesquisa/08_padroes_do_ecossistema.md` (seção 7, "Repositório e agentes", e seção 9.11); `plano/contrato/dados_00_convencoes.md` (seção 1, fronteiras); `plano/contrato/integracoes.md` (seção 5)
- **Arquivos:** neste repositório, `docs/integracoes/dossie_ecossistema.md`; no repositório `adm01-debug/Promo_Ecossistema`, em PR separada, `ECOSSISTEMA/sistemas/Promo_Comex_V1.md` e as entradas do índice, de `ECOSSISTEMA/indice-maquina.json`, de `ECOSSISTEMA/capitulos/C-PAPEIS-E-FRONTEIRAS.md` e de `ECOSSISTEMA/capitulos/B-MATRIZ-DE-INTEGRACOES.md`

**O que fazer**
1. No repositório `Promo_Ecossistema`, leia um dossiê existente em `ECOSSISTEMA/sistemas/` (por exemplo `Fator_X_V2.md`), o índice, `ECOSSISTEMA/indice-maquina.json` e os capítulos `C-PAPEIS-E-FRONTEIRAS.md` e `B-MATRIZ-DE-INTEGRACOES.md`. Copie a estrutura real. Se ela divergir do que está na pesquisa 08, vale o repositório.
2. Escreva primeiro, neste repositório, `docs/integracoes/dossie_ecossistema.md` com o texto do dossiê, para ficar versionado junto do sistema.
3. Conteúdo do dossiê: nome (`Promo_Comex_V1`), nome curto (`comex`), para que serve, repositório, projeto Supabase (nome e `ref`, sem chave), hospedagem do front, situação (em que fase está), módulos, e o contrato de quatro partes do passo 4.
4. Contrato "dono de, lê de, entrega, nunca faz". Dono de: processo de importação; pedido ao exterior; fornecedor estrangeiro; inteligência de mercado (importadores acompanhados, embarques, pares importador e fornecedor); simulação de custo de importação e parâmetros fiscais da importação; embarques, documentos e declarações de importação. Lê de: Gifts (produto e NCM de catálogo, por credencial de leitura própria); Finance (empresas do grupo, pela chave `finance_empresa_id`, e a volta do pagamento); Singu (chave do fornecedor nacional); Estoki (recebimento conferido); Departamento Pessoal (pessoas e acessos, pelo kit). Entrega: os eventos da seção 5.3 de `integracoes.md` (chegada prevista e desembaraço ao Estoki; pedido de pagamento ao exterior, suspensão e numerário ao Finance; cancelamento ao Estoki e ao Finance; proposta de cadastro de fornecedor ao Singu; proposta de revisão de NCM e custo importado ao Gifts); tarefas no próprio quadro; avisos a colaboradores pelo Zapp. Nunca faz: pagar; transmitir declaração; emitir nota fiscal; cadastrar produto de catálogo; cadastrar fornecedor nacional; lançar estoque; contratar frete rodoviário; conversar com terceiro fora do Zapp; exportar dado; apagar dado.
5. Abra uma branch no `Promo_Ecossistema`, acrescente o dossiê em `ECOSSISTEMA/sistemas/Promo_Comex_V1.md`, a linha no índice, a entrada em `indice-maquina.json`, o contrato de quatro partes no capítulo de papéis e fronteiras e, na matriz de integrações, os 11 tipos de evento propostos (seção 5.3 de `integracoes.md`, com `pagamento_exterior.suspenso` e `importacao.cancelada`), com a chave de negócio de cada um e marcados como propostos. As chaves de `importacao.etapa_alterada`, `importacao.chegada_prevista`, `pagamento_exterior.solicitado` e `pagamento_exterior.suspenso` levam `{sequencia}`.
6. Abra a PR nesse repositório, com a causa, o que foi verificado e a ligação para a PR dos tipos de evento no kit (E285). Deixe aberta para o dono.
7. Em `PROGRESSO.md` deste repositório, registre o endereço da PR e a situação.

**Detalhes que não podem faltar**
- Mudança em outro repositório: a PR fica aberta para o dono, sem mesclar. O executor não altera nenhum outro arquivo do `Promo_Ecossistema`.
- O dossiê declara as decisões do dono que mudam fronteira, fechadas em 27/12/2026: D-03, registro no Comex e lançamento à mão no Finance, com o evento preparado; D-04, fornecedor estrangeiro mora no Comex, com proposta de cadastro ao Singu; D-05, o pedido de importação é do Comex, com chave para espelhar no Supply; D-06, o Gifts decide o NCM e o Comex propõe; D-07, o recebimento é lançado no Comex até a integração com o Estoki. Elas valem para o Comex; o que exige mudança em outro sistema continua proposta até a PR daquele sistema ser aprovada.
- Quem publica: `mover_processo_etapa` e `fechar_processo` publicam os próprios eventos; não há gatilho repetido.
- Pendências que o dossiê lista para os outros sistemas: o nome `comex` precisa entrar na lista de origens dos contratos do kit que têm lista fechada e no cadastro de projetos do Zapp; o Finance hoje só aceita pedido de pagamento vindo do Supply, com favorecido que tenha CNPJ.
- Nível de integração em que o sistema está (0, 1 ou 2) e o que falta para o próximo.
- Nenhum segredo, nenhuma chave, nenhum dado de pessoa.

**Pronto quando**
- [ ] `docs/integracoes/dossie_ecossistema.md` existe neste repositório
- [ ] A PR no `Promo_Ecossistema` está aberta, com o dossiê, o índice, o índice de máquina, o contrato de quatro partes e os eventos propostos
- [ ] O dossiê segue a estrutura de um dossiê existente
- [ ] As cinco decisões de fronteira aparecem como decididas, com a data, e o que depende de outro sistema aparece como proposta
- [ ] O endereço da PR está em `PROGRESSO.md`
- [ ] Nada foi mesclado

**Como verificar**
Abra a PR no `Promo_Ecossistema`: os arquivos alterados são só os cinco listados. Compare os títulos do dossiê com os de `ECOSSISTEMA/sistemas/Fator_X_V2.md`: são os mesmos. Se o repositório tiver verificação automática do índice, ela passa na PR.

**Não fazer**
- Não mesclar a PR nem escrever direto na `main` do `Promo_Ecossistema`.
- Não alterar dossiê de outro sistema.
- Não declarar integração ligada que não foi provada com teste de rota.

## Anotações de quem escreveu a fase

Pontos ainda sem resposta no contrato. O executor relata na PR o que encontrar.

- E479: `conhecimento_artigo` não tem campo para ligar um artigo ao passo de um modelo de lista de verificação nem para listar rotas; a ligação fica em `verificacao_modelo_item.ajuda_md` e no corpo do artigo.
- E480: o contrato não traz a estrutura do dossiê nem o formato de `indice-maquina.json` do `Promo_Ecossistema`; a etapa manda copiar de um dossiê existente.
