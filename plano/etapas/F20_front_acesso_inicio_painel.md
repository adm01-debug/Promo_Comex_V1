# F20 — Front: acesso, início e painel

Objetivo da fase: entregar as primeiras telas de verdade sobre a fundação da F19: entrar, recuperar e definir senha, sem acesso, página não encontrada, o painel (torre de controle) com todos os cartões, exceções, pendências, tarefas, notificações, busca e a conta do usuário. Antes desta fase precisam estar prontos: a fundação do front (F19); o banco com `perfil_atual`, as visões `vw_painel_contadores`, `vw_excecoes`, `vw_processo_prazos`, `vw_minhas_pendencias`, `vw_pagamento_agenda`, `vw_conteiner_free_time`, `vw_radar_uso` e `vw_embarque_rastreio`, as funções `reconhecer_alerta`, `resolver_alerta`, `marcar_checklist_item`, `busca_global` e `painel_indicadores` (F01 e F12); o kit de tarefas instalado, com o quadro "Importação" (E020 a E023) e as regras do Comex (E294); e os dados de demonstração (E220). No fim da fase: um usuário de cada papel entra, cai no painel, vê só o que o papel permite, trata exceções e pendências e abre o quadro de tarefas. Como conferir a fase inteira: `supabase db reset && npm run verificar` verde; entrar com o usuário comprador das sementes da E031 e ver, no painel, o contador de processos ativos igual a `select count(*) from vw_kanban_processo;`; entrar com o usuário leitor e não ver o cartão de pagamentos; abrir `/tarefas` e ver o quadro "Importação".

Contrato desta fase: `plano/contrato/telas_1_acesso_inicio_processos.md` (regras válidas para todas as telas e as seções Acesso e Início), `plano/contrato/telas_3_financeiro_simuladores_cadastros.md` (tela `/perfil`), `plano/contrato/dados_11_visoes_e_funcoes.md`, `plano/contrato/dados_01_base_e_transversais.md`, `plano/contrato/dados_10_conhecimento_riscos.md` (alertas) e `plano/contrato/permissoes.md`. Kit de tarefas: `pesquisa/08_padroes_do_ecossistema.md`, seções 4 e 9.2.

## Regras comuns da fase

Valem para todas as etapas deste arquivo.

1. **A página já existe.** A E301 criou a página provisória de cada rota, no caminho citado em "Arquivos". Edite essa página e mantenha a linha da rota em `src/routes/AppRoutes.tsx`. Não crie arquivo duplicado.
2. **Nomes vêm dos tipos gerados.** O contrato descreve as visões em texto. Coluna de visão e de tabela e argumento de função são os de `src/integrations/supabase/types.ts`. Faltou campo que a tela precisa: pare, registre em `PROGRESSO.md` (seção "Achados") e não crie visão, coluna nem função.
3. **Reutilize a fundação.** Estados (E303), `TabelaDados` (E304), `Formulario` e campos (E305), seletores (E306), `VisoesSalvas` e preferências (E309), `useTempoReal`, avisos e `DialogoDeConfirmacao` (E310), paleta e `ResultadosAgrupados` (E311), dicas (E312), formatos (E313), `CartaoIndicador` e gráficos (E314), `MapaBase` (E315), `ModuleErrorBoundary` (E316). Não recrie nenhum.
4. **Papéis.** Na tela, use os valores do enum `app_role`: `admin` (administrador), `diretor`, `coordinator` (coordenador), `buyer` (comprador), `finance` (financeiro), `assistente`, `viewer` (leitor). A tela só esconde; quem decide é o banco. Erro de permissão vira mensagem, nunca tela quebrada.
5. **Valores financeiros.** Leitor e assistente não veem valores. Use `usePermissoes().veFinanceiro` (E300) antes de mostrar coluna ou cartão com valor.
6. **Tempo real.** As tabelas publicadas são `processo_importacao`, `processo_checklist_item`, `notifications`, `rastreio_evento` e `alerta` (`docs/banco/realtime.md`, E126). O aviso serve só de sinal: a tela invalida a consulta e relê a visão.
7. **Textos e testes.** Textos em `src/locales/pt/<módulo>.json`; testes em pasta `__tests__` ou em arquivo `.test.tsx` ao lado da página, com `renderComProvedores` (E300) e `supabaseSimulado` (E298); cada tela testa o fluxo principal e o estado de erro.
8. **Molde.** `SUP:` quer dizer arquivo do repositório `adm01-debug/Promo_Supply_V2`, branch `main`, lido no dia da execução. Se o arquivo do molde estiver diferente do que a etapa descreve, vale o molde, e a diferença vai escrita na PR.

### E317 — Criar a tela de entrada
- **Fase:** F20 · **Tipo:** tela
- **Depende de:** E025, E030, E031, E300, E301, E302, E303, E305, E313, E316
- **Contrato:** tela `/entrar`, componentes `FormularioEntrar` e `LogoSistema` (`plano/contrato/telas_1_acesso_inicio_processos.md`); função `perfil_atual` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `src/pages/entrar/Entrar.tsx`, `src/features/acesso/components/FormularioEntrar.tsx`, `src/features/acesso/schemas/entrar.ts`, `src/features/acesso/redirecionamento.ts`, `src/locales/pt/acesso.json`, `src/features/acesso/__tests__/FormularioEntrar.test.tsx`, `src/features/acesso/__tests__/redirecionamento.test.ts`

**O que fazer**
1. Em `schemas/entrar.ts`, crie o esquema zod: `email` (e-mail válido) e `senha` (texto não vazio).
2. Crie `FormularioEntrar` sobre o `Formulario` da E305: campo "E-mail" (`type="email"`, `autocomplete="username"`), campo "Senha" (`type="password"`, `autocomplete="current-password"`, com botão de mostrar e ocultar), botão "Entrar" e a ligação "Esqueci minha senha", para `/recuperar-senha`.
3. No envio, chame `useAuth().entrar(email, senha)`, que usa `supabase.auth.signInWithPassword`, e espere o perfil de `perfil_atual()` carregar.
4. Crie `redirecionamento.ts` com `destinoAposEntrar(search)`: lê o parâmetro `redirect` e só o aceita se for caminho interno (começa com `/`, não começa com `//`, não tem `\` nem esquema) e se não for `/entrar`, `/recuperar-senha` nem `/definir-senha`. Fora disso, devolve `/`.
5. Depois de entrar: usuário sem papel vai para `/sem-acesso`; usuário com papel vai para `destinoAposEntrar`.
6. Monte `Entrar.tsx` no lugar da página provisória: página centralizada, com `LogoSistema` (E302), o título "Entrar" e o `FormularioEntrar`. Quem abre `/entrar` já com sessão e papel é levado direto ao destino.
7. Trate os erros: credencial recusada mostra "E-mail ou senha incorretos."; resposta 429 mostra "Muitas tentativas. Aguarde alguns minutos e tente de novo."; falha de rede usa a mensagem de `traduzirErro`.
8. Escreva os testes do formulário (sucesso, credencial recusada, 429, usuário sem papel) e de `destinoAposEntrar` (caminho interno, endereço externo, `//`, as três rotas de acesso).
9. Com a tela pronta, cumpra o roteiro de conferência visual da F19, descrito em "Detalhes", e cole o resultado na PR.

**Detalhes que não podem faltar**
- A mensagem de erro não revela se o e-mail existe: o texto é o mesmo para e-mail inexistente, senha errada, e-mail não confirmado e conta desativada.
- Não há "Criar conta" nem entrada por rede social: usuário novo chega por convite (E453).
- Durante o envio, o botão fica desabilitado, com indicador. Depois de erro, a senha é limpa e o foco volta para ela; o erro usa `role="alert"`.
- O foco inicial fica no e-mail. Enter envia.
- E-mail e senha não vão para a telemetria nem para o console.
- Não existe "lembrar de mim": a sessão segue o que o Auth define (E030).
- Roteiro visual da F19, com os usuários das sementes da E031: (1) administrador vê treze módulos no menu; (2) leitor não vê Financeiro, Planejamento nem Configurações, e `/config/usuarios` mostra "sem permissão"; (3) com 360 px, o menu abre em gaveta e fecha com Esc; (4) o tema trocado continua depois de recarregar; (5) Ctrl+K abre a paleta; (6) o sino aparece no cabeçalho; (7) cinco rotas provisórias de módulos diferentes abrem, e `?estado=carregando` e `?estado=erro` mostram os estados; (8) "Sair" volta para `/entrar` e o botão de voltar do navegador não mostra dado.

**Pronto quando**
- [ ] Entrar com o usuário comprador das sementes leva ao painel `/`
- [ ] Abrir `/processos/lista?q=demo` sem sessão leva a `/entrar?redirect=…` e, depois de entrar, volta ao mesmo endereço, com o parâmetro
- [ ] `redirect=https://exemplo.com` e `redirect=//exemplo.com` levam a `/`
- [ ] Usuário sem papel vai para `/sem-acesso`
- [ ] Senha errada e e-mail inexistente mostram exatamente o mesmo texto
- [ ] Os oito itens do roteiro visual da F19 estão conferidos e descritos na PR

**Como verificar**
`npm run test -- src/features/acesso` verde. Roteiro: `supabase start && supabase db reset`; `npm run dev`; abrir `http://localhost:8080/processos`; a URL vira `/entrar?redirect=%2Fprocessos`; entrar com o usuário comprador das sementes da E031; a URL volta para `/processos`. Sair; entrar com senha errada: aparece "E-mail ou senha incorretos." e o campo de senha fica vazio.

**Não fazer**
- Não criar as telas de recuperar e de definir senha (E318) nem a de sem acesso (E319).
- Não criar cadastro de usuário, convite nem troca de papel (E453).
- Não criar segundo fator de autenticação.

### E318 — Criar as telas de recuperar e de definir senha
- **Fase:** F20 · **Tipo:** tela
- **Depende de:** E030, E300, E301, E303, E305, E313, E317
- **Contrato:** telas `/recuperar-senha` e `/definir-senha` (`plano/contrato/telas_1_acesso_inicio_processos.md`)
- **Arquivos:** `src/pages/recuperar-senha/RecuperarSenha.tsx`, `src/pages/definir-senha/DefinirSenha.tsx`, `src/features/acesso/schemas/senha.ts`, `src/features/acesso/hooks/useLinkDeSenha.ts`, `src/locales/pt/acesso.json`, `src/features/acesso/__tests__/RecuperarSenha.test.tsx`, `src/features/acesso/__tests__/DefinirSenha.test.tsx`

**O que fazer**
1. `RecuperarSenha.tsx`: campo "E-mail", botão "Enviar link" e a ligação "Voltar para entrar". No envio, chame `supabase.auth.resetPasswordForEmail(email, { redirectTo: <origem do navegador> + '/definir-senha' })`.
2. Depois do envio, com sucesso ou com erro, mostre sempre o mesmo texto: "Se houver uma conta com esse e-mail, enviamos um link para definir a senha. Confira a caixa de entrada e o spam." O botão fica desabilitado por 60 segundos, com a contagem visível.
3. Em `schemas/senha.ts`, crie o esquema: `senha` com mínimo de 10 caracteres e `confirmacao` igual à senha.
4. Crie `useLinkDeSenha()`. Ao abrir `/definir-senha`, ele guarda se o endereço chegou com dados de link do Auth (na consulta ou no fragmento) e espera o `supabase-js` trocar o link por sessão (`onAuthStateChange` e `getSession()`). Devolve `verificando`, `valido` ou `invalido`. É `invalido` quando o endereço traz o parâmetro `error`, quando não chegou com dados de link ou quando não há sessão depois de 5 segundos.
5. `DefinirSenha.tsx` com link válido: campos "Nova senha" e "Repita a nova senha" (`autocomplete="new-password"`), contagem de caracteres e o botão "Gravar senha". No envio, chame `supabase.auth.updateUser({ password })`.
6. Em sucesso: aviso "Senha gravada.", limpeza do fragmento do endereço com `history.replaceState` e ida para `/`. O `ProtectedRoute` leva a `/sem-acesso` quem ainda não tem papel.
7. Com link inválido: "Este link venceu ou já foi usado.", o botão "Pedir outro link" (para `/recuperar-senha`) e a frase "Se você recebeu um convite, peça ao administrador um novo convite."
8. Escreva os testes: mesma mensagem com e sem erro do Auth; botão travado por 60 segundos; senha com 9 caracteres recusada; confirmação diferente recusada; os três estados do link; sucesso levando a `/`.

**Detalhes que não podem faltar**
- Em `/recuperar-senha`, nada na tela, no tempo de resposta visível ou no console pode indicar se o e-mail existe.
- `/definir-senha` serve ao convite e à recuperação: os dois chegam com sessão temporária criada pelo link.
- Quem abre `/definir-senha` sem ter vindo de um link, mesmo com sessão, vê o estado de link inválido: a troca de senha desta tela vale só para quem chegou pelo link.
- O mínimo de 10 caracteres vale na tela e no Auth (E030). Se o Auth recusar a senha, mostre "A senha não atende às regras: mínimo de 10 caracteres."
- O endereço `/definir-senha` precisa estar na lista de endereços de retorno do Auth (E030). Se o link abrir em `/`, o defeito está nessa lista: pare e registre em `PROGRESSO.md`.
- A senha não vai para a telemetria, para o console nem para estado global.
- As duas rotas são públicas (sem `ProtectedRoute`) e não têm menu.

**Pronto quando**
- [ ] Pedir o link para um e-mail das sementes e para um e-mail inexistente mostra o mesmo texto nos dois casos
- [ ] No banco local, o e-mail de recuperação chega à caixa de teste do Supabase CLI e o link abre `/definir-senha` com os campos de senha
- [ ] Senha de 9 caracteres é recusada com a mensagem do campo
- [ ] Depois de gravar, entrar com a senha nova funciona e com a antiga não
- [ ] `/definir-senha` aberta sem link mostra "Este link venceu ou já foi usado."
- [ ] Depois de gravar, o endereço não tem mais fragmento

**Como verificar**
`npm run test -- src/features/acesso` verde. Roteiro no banco local: em `/recuperar-senha`, pedir o link para o usuário assistente das sementes; abrir a caixa de e-mail de teste do Supabase CLI (o endereço aparece em `supabase status`); clicar no link; gravar uma senha de 12 caracteres; cair no painel; sair e entrar com a senha nova.

**Não fazer**
- Não criar troca de senha dentro de `/perfil` (não está no contrato).
- Não enviar convite (E453).
- Não alterar a configuração do Auth (E030).

### E319 — Criar as telas de sem acesso e de página não encontrada
- **Fase:** F20 · **Tipo:** tela
- **Depende de:** E300, E301, E302, E303, E311, E316, E317
- **Contrato:** telas `/sem-acesso` e `/nao-encontrada` (`plano/contrato/telas_1_acesso_inicio_processos.md`)
- **Arquivos:** `src/pages/sem-acesso/SemAcesso.tsx`, `src/pages/nao-encontrada/NaoEncontrada.tsx`, `src/locales/pt/acesso.json`, `src/pages/sem-acesso/SemAcesso.test.tsx`, `src/pages/nao-encontrada/NaoEncontrada.test.tsx`

**O que fazer**
1. `SemAcesso.tsx`, fora do `LayoutAutenticado` (sem menu), com `LogoSistema`: título "Sua conta ainda não tem acesso" e o texto "Você entrou como <e-mail>, mas ainda não recebeu um papel no Promo Comex. Peça a liberação ao administrador do sistema e diga qual é a sua função: comprador, financeiro, coordenador, assistente ou leitor."
2. Dois botões: "Já fui liberado, verificar de novo", que refaz a consulta de `perfil_atual()` e, havendo papel, leva a `/`; e "Sair", que chama `sair()`.
3. A consulta do perfil também é refeita quando a aba volta a ter foco.
4. Quem abre `/sem-acesso` já com papel é levado a `/`. Sem sessão, o `ProtectedRoute` leva a `/entrar`.
5. `NaoEncontrada.tsx`, dentro do `LayoutAutenticado`: título "Página não encontrada", o endereço pedido em texto, o botão "Voltar ao painel" (para `/`), o botão "Buscar no sistema" (abre a `PaletaDeComandos` da E311) e um campo de busca que leva a `/busca?q=<termo>`.
6. A rota `*` desenha o mesmo componente sem trocar o endereço: a pessoa continua vendo o que digitou.
7. Registre na telemetria o evento informativo `rota_inexistente`, com o caminho sem os parâmetros de consulta. Não registre como erro.
8. Escreva os testes: verificar de novo com e sem papel; sair; redirecionamento de quem já tem papel; os dois botões e o campo da página não encontrada; evento registrado.

**Detalhes que não podem faltar**
- `/sem-acesso` não mostra menu nem dado nenhum do sistema, e não lista nomes de administradores: usuário sem papel não lê os papéis de ninguém.
- Sem sessão, endereço inexistente leva a `/entrar`: quem não entrou não descobre quais rotas existem.
- Registro que não existe (`/processos/<id inexistente>`) não é esta tela: é o estado vazio da própria tela de detalhe.
- O título da aba do navegador é "Página não encontrada · <VITE_APP_NAME>".
- O endereço pedido é texto do usuário: mostre como texto, nunca como HTML nem como ligação.
- Papel insuficiente para uma rota existente não é esta tela: é o `EstadoSemPermissao`, dentro do layout.

**Pronto quando**
- [ ] Usuário das sementes sem papel (crie um no banco local, sem linha em `user_roles`) entra e cai em `/sem-acesso`, sem menu
- [ ] Depois de receber um papel no banco, "Já fui liberado, verificar de novo" leva ao painel sem novo login
- [ ] `/rota-que-nao-existe`, com sessão, mostra "Página não encontrada" dentro do layout, com o endereço digitado
- [ ] "Buscar no sistema" abre a paleta de comandos
- [ ] `/rota-que-nao-existe`, sem sessão, leva a `/entrar`
- [ ] A telemetria recebe `rota_inexistente` como evento, e não como erro (teste)

**Como verificar**
`npm run test -- src/pages/sem-acesso src/pages/nao-encontrada` verde. No banco local: `insert into user_roles (user_id, role) values ('<id do usuário sem papel>', 'viewer');` e, na tela, clicar em "Já fui liberado, verificar de novo": abre o painel.

**Não fazer**
- Não criar pedido de acesso por formulário nem envio de e-mail ao administrador.
- Não mostrar a lista de rotas existentes na página não encontrada.

### E320 — Criar o painel: estrutura e faixa de contadores
- **Fase:** F20 · **Tipo:** tela
- **Depende de:** E126, E164, E194, E220, E300, E302, E303, E310, E313, E314, E316, E317
- **Contrato:** tela `/`, componente `FaixaContadores`, linhas "Ações" e "Regras" (`plano/contrato/telas_1_acesso_inicio_processos.md`); visão `vw_painel_contadores` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `src/pages/inicio/Painel.tsx`, `src/features/inicio/components/CartaoDoPainel.tsx`, `src/features/inicio/components/FaixaContadores.tsx`, `src/features/inicio/components/SeletorDePeriodo.tsx`, `src/features/inicio/hooks/usePainelContadores.ts`, `src/features/inicio/hooks/usePainelTempoReal.ts`, `src/features/inicio/destinosDosContadores.ts`, `src/locales/pt/inicio.json`, `src/features/inicio/__tests__/FaixaContadores.test.tsx`

**Correções das simulações (valem sobre o texto abaixo)**
- Os contadores abrem `/processos/lista` com `macrofase` ou `etapa`. `ocorrencia` chega pelo Realtime: dispense a repetição a cada 60 segundos.

**O que fazer**
1. Monte `Painel.tsx` no lugar da página provisória: título "Painel", `SeletorDePeriodo` (30, 90 ou 365 dias, gravado em `?periodo=`; é usado pelos cartões da E322) e uma grade com áreas nomeadas: `contadores` no topo; coluna principal com `excecoes`, `prazos`, `grafico` e `mapa`; coluna lateral com `pagamentos`, `freetime`, `radar`, `achados` e `moedas`.
2. Em tela estreita, a grade vira uma coluna, nesta ordem: contadores, exceções, prazos, pagamentos, free time, gráfico, mapa, Radar, achados e moedas.
3. Crie `CartaoDoPainel`: a moldura de cada bloco, com título, ligação "ver tudo" e o conteúdo dentro de um `ModuleErrorBoundary module="inicio"` próprio. É o que faz cada cartão carregar sozinho e falhar sozinho.
4. `usePainelContadores()`: lê `vw_painel_contadores`, com `staleTime` de 30 segundos. Se a visão devolver uma linha por empresa, use a da empresa atual.
5. `FaixaContadores`: oito `CartaoIndicador` (E314), nesta ordem: processos ativos; em produção; em trânsito; no porto; em despacho; licenças pendentes; exigências abertas; alertas críticos. Cada um com `href` tirado de `destinosDosContadores.ts`.
6. `destinosDosContadores.ts`, único lugar em que os destinos ficam escritos: processos ativos → `/processos/lista`; em produção → `/processos/lista?macrofase=produzir`; em trânsito → `/processos/lista?macrofase=transitar`; no porto → `/processos/lista?etapa=chegada`; em despacho → `/processos/lista?etapa=despacho`; licenças pendentes → `/processos/calendario?tipos=<tipo de validade de licença>`; exigências abertas → `/processos/calendario?tipos=<tipo de prazo de exigência>`; alertas críticos → `/excecoes?severidade=critica`. Os valores de `tipos` são os que `vw_processo_prazos` devolve.
7. `usePainelTempoReal()`: com `useTempoReal` (E310), assine `INSERT` e `UPDATE` de `processo_importacao` e de `alerta` e invalide `chaves.inicio.contadores()` e `chaves.inicio.excecoes()`. Enquanto o canal estiver fora, as duas consultas se repetem a cada 60 segundos.
8. Escreva os testes: os oito contadores com os números da visão simulada; cada `href`; contador com erro mostrando "—" sem derrubar os outros; aviso simulado do canal refazendo a consulta.

**Detalhes que não podem faltar**
- Papéis: todos. Leitor e assistente veem os oito contadores: são contagens, sem valor em dinheiro.
- A tela não conta nem soma: os números vêm prontos da visão. Zero aparece como "0".
- O filtro de cada destino tem de reproduzir a regra com que a visão conta (leia a definição de `vw_painel_contadores` na migração da E194). Se a regra da visão for outra, ajuste o destino e explique na PR.
- Alertas críticos acima de zero usa o tom `critico`; licenças e exigências acima de zero usam o tom `atencao`.
- `ocorrencia` não está publicada no Realtime: mudança só em ocorrência aparece na repetição de 60 segundos ou quando a aba volta a ter foco.
- Com 360 px, a faixa fica em duas colunas de quatro cartões, sem rolagem horizontal.
- As áreas das E321 e E322 ficam vazias até lá; não ponha cartão provisório. O painel vazio (sem processo) é da E323.

**Pronto quando**
- [ ] O contador "processos ativos" é igual a `select count(*) from vw_kanban_processo;` com o mesmo usuário
- [ ] Clicar em "alertas críticos" abre `/excecoes?severidade=critica`
- [ ] Com a consulta de contadores falhando, a faixa mostra "—" com "Tentar de novo", e o resto da página continua de pé
- [ ] Uma mudança em `processo_importacao` feita direto no banco refaz a consulta dos contadores em até 3 segundos, sem recarregar a página
- [ ] O leitor das sementes vê os oito contadores
- [ ] `destinosDosContadores.ts` é o único arquivo com os endereços de destino

**Como verificar**
`npm run test -- src/features/inicio` verde. No banco local, com os dados de demonstração da E220 e o usuário comprador: `select * from vw_painel_contadores;` devolve os mesmos números que a faixa mostra. Roteiro: abrir `/` com a aba Rede do navegador à vista; no SQL do banco local, rodar `update processo_importacao set prioridade = 'urgente' where id = (select id from processo_importacao limit 1);`; conferir que a consulta de `vw_painel_contadores` é refeita em até 3 segundos, sem recarregar.

**Não fazer**
- Não criar os demais cartões (E321 e E322) nem o roteiro de primeiros passos (E323).
- Não calcular contador no navegador a partir de listas.
- Não assinar no canal tabela fora das cinco publicadas.

### E321 — Completar o painel: exceções, prazos, pagamentos e free time
- **Fase:** F20 · **Tipo:** tela
- **Depende de:** E164, E191, E194, E195, E300, E310, E312, E313, E320
- **Contrato:** tela `/`, componentes `ListaExcecoes`, `ProximosPrazos`, `PagamentosDaSemana` e `FreeTimeEmRisco` e a ação "reconhecer alerta" (`plano/contrato/telas_1_acesso_inicio_processos.md`); visões `vw_excecoes`, `vw_processo_prazos`, `vw_pagamento_agenda` e `vw_conteiner_free_time` e função `reconhecer_alerta` (`plano/contrato/dados_11_visoes_e_funcoes.md`); grupos G19 e G22 (`plano/contrato/permissoes.md`)
- **Arquivos:** `src/features/inicio/components/ListaExcecoes.tsx`, `src/features/inicio/components/ProximosPrazos.tsx`, `src/features/inicio/components/PagamentosDaSemana.tsx`, `src/features/inicio/components/FreeTimeEmRisco.tsx`, `src/features/inicio/hooks/usePainelExcecoes.ts`, `src/features/inicio/hooks/usePainelPrazos.ts`, `src/features/inicio/hooks/usePainelPagamentos.ts`, `src/features/inicio/hooks/usePainelFreeTime.ts`, `src/features/inicio/hooks/useReconhecerAlerta.ts`, `src/pages/inicio/Painel.tsx`, `src/features/inicio/__tests__/CartoesOperacao.test.tsx`

**Correções das simulações (valem sobre o texto abaixo)**
- `vw_pagamento_agenda` só é carregada para comprador, coordenador, financeiro, diretor e administrador.

**O que fazer**
1. `ListaExcecoes`: lê `vw_excecoes` e mostra as 8 mais graves (da severidade `critica` para a `informativa` e, dentro de cada uma, a mais antiga primeiro). Cada linha: selo de severidade com ícone e texto, título, código do processo com ligação para `/processos/:id`, idade ("há 3 dias") e responsável. Rodapé "Ver todas", para `/excecoes`.
2. Nas linhas que são alerta com situação `aberto`, ponha a ação "Reconhecer": `useReconhecerAlerta` chama `reconhecer_alerta(alerta_id)` com `meta.sucesso = "Alerta reconhecido"` e invalida exceções e contadores.
3. `ProximosPrazos`: lê `vw_processo_prazos` por data. Mostra os vencidos (dias restantes negativos: "venceu há N dias", em tom crítico) e os dos próximos 14 dias, até 10 linhas: ícone do tipo, descrição, processo, data, dias restantes e responsável. Tem a chave "Só os meus" (filtra pelo responsável igual ao usuário) e a ligação "Ver calendário", para `/processos/calendario`.
4. `PagamentosDaSemana`: lê `vw_pagamento_agenda` com vencimento de hoje até domingo, mais os vencidos. Cada linha: descrição, processo, vencimento, valor na moeda e em reais (a visão já traz pela taxa do dia) e os selos de trava (conta não verificada, condição não cumprida, inspeção reprovada). Ligação "Ver agenda", para `/financeiro/pagamentos`, só para quem `hasRole(PAPEIS_POR_HREF['/financeiro/pagamentos'])`.
5. `FreeTimeEmRisco`: lê `vw_conteiner_free_time` nas faixas atenção, vencendo e vencido, por dias restantes. Cada linha: número do contêiner (`formatarConteiner`), processo, fim do free time e dias restantes ("vencido há N dias" quando negativo). Diária e valor acumulado estimado só aparecem com `veFinanceiro`. Ligação "Ver todos", para `/conteineres`, e `DicaContextual chave="embarque.free_time"` no título.
6. Ponha os quatro, cada um dentro de um `CartaoDoPainel`, nas áreas `excecoes`, `prazos`, `pagamentos` e `freetime` do `Painel.tsx`.
7. `PagamentosDaSemana` só é montado quando `usePermissoes().veFinanceiro` é verdadeiro. Para leitor e assistente, o cartão não existe e a área fecha.
8. Escreva os testes: ordem por severidade; reconhecer chamando a função e mudando a linha para "reconhecido"; prazos vencidos no topo; cartão de pagamentos ausente para `viewer`; colunas de valor do free time ausentes para `assistente`; cada cartão com erro isolado.

**Detalhes que não podem faltar**
- Cada cartão tem consulta, estados e limite de erro próprios (`ConteudoComEstados` com `compacto`).
- Frases de vazio: "Nenhuma exceção aberta. Tudo dentro do previsto."; "Nenhum prazo nos próximos 14 dias."; "Nenhum pagamento vence esta semana."; "Nenhum contêiner com free time em risco."
- Reconhecer não resolve: o alerta continua na lista, marcado como reconhecido, até ser resolvido em `/excecoes` (E324). Quem pode reconhecer é decidido pela função; se ela recusar, mostre a mensagem que vier.
- A ordem por severidade usa a coluna de ordem que a visão trouxer. Se a visão não tiver essa coluna, faça uma consulta por severidade, da mais alta para a mais baixa, até completar 8 linhas, e registre em "Achados".
- "Semana" vai de segunda a domingo, no fuso do navegador. Datas `date` são formatadas sem passar por fuso.
- A tela não soma valores: o total de pagamentos da semana, se aparecer, é o número que `vw_painel_contadores` traz.
- Toda linha é acessível por teclado e leva ao processo.

**Pronto quando**
- [ ] Os quatro cartões aparecem para o comprador das sementes, com os dados de demonstração
- [ ] "Reconhecer" muda a linha para reconhecido sem recarregar, e `select status, reconhecido_por from alerta where id = '<id>';` confirma
- [ ] O leitor não tem o cartão de pagamentos no documento, e o assistente não vê diária nem valor acumulado
- [ ] "Ver agenda" não aparece para o comprador
- [ ] Forçar erro em uma das quatro consultas deixa os outros três cartões funcionando (teste)
- [ ] Um prazo vencido aparece antes dos prazos futuros, com "venceu há N dias"

**Como verificar**
`npm run test -- src/features/inicio` verde. No banco local, com o usuário comprador: `select count(*) from vw_excecoes;`, `select count(*) from vw_processo_prazos where data <= current_date + 14;` e `select count(*) from vw_conteiner_free_time;` batem com o que os cartões mostram (até o limite de linhas de cada um). Se não houver alerta aberto, rode `select rotina_avaliar_alertas();` no banco local para gerar os alertas dos dados de demonstração. Entrar como leitor e conferir que o cartão de pagamentos não existe.

**Não fazer**
- Não criar a tela `/excecoes` (E324) nem as ações de resolver, atribuir e adiar.
- Não liberar pagamento nem registrar devolução de contêiner pelo painel.
- Não criar os cartões de gráfico, mapa, Radar, achados e moedas (E322).

### E322 — Completar o painel: gráficos, mapa, Radar, achados e moedas
- **Fase:** F20 · **Tipo:** tela
- **Depende de:** E042, E105, E109, E193, E195, E300, E312, E313, E314, E315, E320
- **Contrato:** tela `/`, componentes `GraficoProcessosPorEtapa`, `MiniMapaEmbarques`, `MedidorRadar`, `AchadosInteligencia` e `CotacaoMoedas` (`plano/contrato/telas_1_acesso_inicio_processos.md`); função `painel_indicadores` e visões `vw_radar_uso` e `vw_embarque_rastreio` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabelas `monitoramento_achado` (`plano/contrato/dados_04_inteligencia.md`), `cotacao_moeda` e `moeda` (`plano/contrato/dados_02_referencia.md`)
- **Arquivos:** `src/features/inicio/components/GraficoProcessosPorEtapa.tsx`, `src/features/inicio/components/MiniMapaEmbarques.tsx`, `src/features/financeiro/components/MedidorRadar.tsx`, `src/features/inicio/components/AchadosInteligencia.tsx`, `src/features/inicio/components/CotacaoMoedas.tsx`, `src/features/inicio/hooks/usePainelIndicadores.ts`, `src/features/inicio/hooks/usePainelEmbarques.ts`, `src/features/financeiro/hooks/useRadarUso.ts`, `src/features/inicio/hooks/usePainelAchados.ts`, `src/features/inicio/hooks/useCotacaoDoDia.ts`, `src/pages/inicio/Painel.tsx`, `src/features/inicio/__tests__/CartoesAnalise.test.tsx`

**O que fazer**
1. `usePainelIndicadores(periodo)`: chama `painel_indicadores(inicio, fim)`, com `fim` igual a hoje e `inicio` igual a hoje menos o número de dias do `SeletorDePeriodo`.
2. `GraficoProcessosPorEtapa`: `GraficoDeBarras` horizontal (E314), com uma barra por etapa do Kanban, na ordem de `kanban_etapa.ordem`. Os números são a parte de processos por etapa do JSON de `painel_indicadores` (o formato é o da função criada na E193: leia o teste pgTAP dela). Clicar em uma barra abre `/processos/lista?etapa=<código>`.
3. `MiniMapaEmbarques`: `MapaBase` (E315) com `interativo={false}`. Os pontos são os embarques de `vw_embarque_rastreio` com rastreio ativo e última posição conhecida (rótulo: código do processo; descrição: navio e ETA). Abaixo do mapa, "N embarques sem posição", quando houver. A ligação do cartão leva a `/processos/mapa`.
4. `MedidorRadar`, em `src/features/financeiro/components/` (a E423 reutiliza): `Medidor` (E314) com a linha de `vw_radar_uso` da empresa atual: limite, usado na janela de seis meses, comprometido e saldo, em dólar. Texto: "US$ X usados e US$ Y comprometidos de US$ Z; saldo US$ W". Mostra a data em que o próximo valor sai da janela e `DicaContextual chave="processo.radar"`.
5. Casos do Radar: modalidade `ilimitada` mostra "Habilitação sem limite", sem medidor; `nao_habilitada` mostra "Empresa sem habilitação no Radar" e, para quem pode abrir `/cadastros/empresas`, a ligação para lá. A ligação "Ver detalhes", para `/financeiro/radar`, só aparece para os papéis dessa rota.
6. `AchadosInteligencia`: lê `monitoramento_achado` com `visto_em` nulo, os 5 mais recentes por `detectado_em`. Cada linha: ícone do `tipo` (domínio `tipo_achado`), `titulo` e tempo relativo. A ligação "Ver achados", para `/inteligencia/monitoramentos`, só aparece para os papéis dessa rota.
7. `CotacaoMoedas`: para `USD` e `CNY`, lê em `cotacao_moeda` a linha de `tipo_boletim` igual a `fechamento` com a maior `data` e a anterior a ela. Mostra `taxa_venda` com 4 casas, a data ("PTAX de 23/12") e a variação percentual contra a anterior, com seta e texto. `fonte` diferente de `bcb_ptax` leva o selo "fonte reserva".
8. Ponha os cinco em `CartaoDoPainel`, nas áreas `grafico`, `mapa`, `radar`, `achados` e `moedas`, e escreva os testes: gráfico com o JSON simulado; mini mapa com e sem pontos; os três casos do Radar; achados com ligação escondida para `viewer`; cotação com variação e com selo de fonte reserva.

**Detalhes que não podem faltar**
- O painel não chama fonte externa: lê só o banco. Cotação vem da rotina `fonte-bcb-ptax` (E235).
- Frases de vazio: "Nenhum processo ativo no período."; "Nenhum embarque com rastreio ativo."; "Nenhum achado novo."; "Cotação ainda não carregada. A rotina do Banco Central roda em dias úteis."
- Cotação com mais de 4 dias corridos de idade leva o selo "desatualizada".
- Se o JSON de `painel_indicadores` não trouxer processos por etapa, pare e registre em `PROGRESSO.md` (ver Lacunas). Não conte no navegador.
- Sem `VITE_MAPA_ESTILO_URL`, o cartão do mapa mostra a lista dos embarques em texto (comportamento do `MapaBase`).
- O limite do Radar não é valor restrito: o medidor aparece para todos os papéis. Em conta e ordem, a operação conta no limite do adquirente (texto da dica).
- Marcar achado como visto é da E389. Aqui o cartão só lista.
- A variação da cotação é só apresentação de dois números lidos; nenhum outro cálculo é feito na tela.

**Pronto quando**
- [ ] O gráfico mostra uma barra por etapa ativa, e a soma das barras é igual ao contador de processos ativos
- [ ] Clicar na barra de uma etapa abre a lista de processos com `etapa` na URL
- [ ] O cartão de moedas mostra dólar e yuan com a data da cotação de demonstração da E220
- [ ] O `MedidorRadar` cobre os três casos: com limite, `ilimitada` e `nao_habilitada` (teste)
- [ ] A ligação "Ver achados" não aparece para `viewer`
- [ ] Sem `VITE_MAPA_ESTILO_URL`, o cartão do mapa mostra a lista e o resto do painel não muda

**Como verificar**
`npm run test -- src/features/inicio src/features/financeiro` verde. No banco local: `select painel_indicadores(current_date - 90, current_date);` devolve o JSON com os processos por etapa usados no gráfico; `select m.codigo, c.data, c.taxa_venda from cotacao_moeda c join moeda m on m.id = c.moeda_id where m.codigo in ('USD','CNY') order by c.data desc limit 2;` bate com o cartão; `select * from vw_radar_uso;` bate com o medidor.

**Não fazer**
- Não criar a tela `/financeiro/radar` (E423), `/processos/mapa` (E343) nem `/inteligencia/monitoramentos` (E389).
- Não consultar a PTAX direto do navegador.
- Não criar outro medidor de Radar em `src/features/inicio/`.

### E323 — Criar o roteiro de primeiros passos do painel vazio
- **Fase:** F20 · **Tipo:** tela
- **Depende de:** E061, E071, E112, E156, E300, E301, E303, E320, E322
- **Contrato:** tela `/`, linha "Estados" ("vazio = roteiro primeiros passos: cadastrar empresa, importar fornecedores, fazer a primeira simulação"), em `plano/contrato/telas_1_acesso_inicio_processos.md`; tabelas `empresa` (`plano/contrato/dados_03_empresas_parceiros_produtos.md`), `fornecedor_exterior` (`plano/contrato/dados_05_sourcing.md`), `simulacao_custo` (`plano/contrato/dados_09_financeiro_custos.md`) e `processo_importacao` (`plano/contrato/dados_06_processo.md`); grupo G20 (`plano/contrato/permissoes.md`)
- **Arquivos:** `src/features/inicio/components/PrimeirosPassos.tsx`, `src/features/inicio/hooks/usePrimeirosPassos.ts`, `src/pages/inicio/Painel.tsx`, `src/locales/pt/inicio.json`, `src/features/inicio/__tests__/PrimeirosPassos.test.tsx`

**O que fazer**
1. `usePrimeirosPassos()`: quatro contagens, cada uma com `select('id', { count: 'exact', head: true })`: `processo_importacao`, `empresa`, `fornecedor_exterior` e `simulacao_custo`. O painel está vazio quando a contagem de `processo_importacao` é zero.
2. Crie `PrimeirosPassos`: título "Primeiros passos" e a frase "Ainda não há importação em andamento. Comece por aqui:". Abaixo, três passos numerados, cada um com a marca de feito ou a fazer, uma linha de explicação e um botão.
3. Passo 1, "Cadastrar a empresa": "Informe o CNPJ, o estado e a habilitação no Radar." Botão para `/cadastros/empresas`. Feito quando `empresa` tem linha.
4. Passo 2, "Importar fornecedores": "Traga uma lista de fábricas ou cadastre o primeiro fornecedor." Botão para `/fornecedores/listas` e a ligação "ou cadastrar um", para `/fornecedores`. Feito quando `fornecedor_exterior` tem linha.
5. Passo 3, "Fazer a primeira simulação": "Calcule quanto custa trazer um produto, por unidade, antes de comprar." Botão para `/simulador/nova`. Feito quando `simulacao_custo` tem linha.
6. Passo que o papel não pode fazer: o botão fica desabilitado, com o texto "Peça a <papéis>", tirado de `PAPEIS_POR_HREF` da rota de destino e de `ROTULO_DO_PAPEL`.
7. Com os três passos feitos, mostre "Tudo pronto para o primeiro processo" e dois botões: "Criar o primeiro processo" (`/processos/novo`, só para os papéis dessa rota) e "Simular antes de comprar" (`/simulador/nova`). Em qualquer situação, a ligação "Como funciona uma importação" leva a `/conhecimento`.
8. Em `Painel.tsx`: com o painel vazio, mostre a `FaixaContadores`, o `PrimeirosPassos` e o cartão `CotacaoMoedas`, e não monte os outros cartões. Com um processo ou mais, mostre o painel completo, sem o roteiro. Escreva os testes: nenhum passo feito; um, dois e três feitos; papel sem permissão; painel com processo.

**Detalhes que não podem faltar**
- "Feito" quer dizer que existe ao menos uma linha visível para o usuário. Contagem que falha por permissão (leitor e assistente não leem `simulacao_custo`, G20) não vira erro na tela: o passo aparece sem marca, com "Peça a comprador, coordenador, financeiro, diretor ou administrador".
- Só administrador e diretor abrem `/cadastros/empresas`: para os demais, o passo 1 mostra "Peça a administrador ou diretor".
- Os passos não travam um ao outro: a ordem é uma sugestão.
- O roteiro some sozinho quando o primeiro processo nasce: o tempo real da E320 invalida a contagem de `processo_importacao`.
- Não existe botão de dispensar o roteiro, e nada sobre ele é gravado em `preferencia_usuario`.
- O leitor vê o roteiro com os botões desabilitados e a explicação de a quem pedir.
- As contagens usam `head: true`: nenhuma linha é trazida.

**Pronto quando**
- [ ] Em banco sem processo, o painel mostra a faixa de contadores zerada, o roteiro e as moedas, e nenhum outro cartão
- [ ] Depois de cadastrar um fornecedor no banco, o passo 2 aparece como feito
- [ ] Para `viewer`, os três botões estão desabilitados, com "Peça a …"
- [ ] Com os três passos feitos, aparecem "Criar o primeiro processo" e "Simular antes de comprar"
- [ ] Com um processo no banco, o roteiro não é montado (teste)
- [ ] Erro de permissão na contagem de `simulacao_custo` não mostra `EstadoErro`

**Como verificar**
`npm run test -- src/features/inicio` verde. No banco local, sem os dados de demonstração (comente `./seeds/dev/*.sql` em `supabase/config.toml`, rode `supabase db reset` e desfaça a mudança depois): entrar como administrador e ver o roteiro com os passos a fazer. Voltar os dados de demonstração e ver o painel completo, sem o roteiro.

**Não fazer**
- Não criar as telas de destino (empresas na E443, listas na E404, simulador na E424, novo processo na E344).
- Não criar assistente passo a passo nem vídeo de ajuda.
- Não commitar `supabase/config.toml` com a linha das sementes de demonstração comentada.

### E324 — Criar a tela de exceções
- **Fase:** F20 · **Tipo:** tela
- **Depende de:** E123, E163, E164, E191, E194, E300, E304, E305, E306, E310, E313, E321
- **Contrato:** tela `/excecoes`, componentes `TabelaExcecoes` e `PainelOrientacao` (`plano/contrato/telas_1_acesso_inicio_processos.md`); visão `vw_excecoes` e funções `reconhecer_alerta` e `resolver_alerta` (`plano/contrato/dados_11_visoes_e_funcoes.md`); tabelas `alerta` e `regra_alerta` e domínios `severidade` e `status_alerta` (`plano/contrato/dados_10_conhecimento_riscos.md` e `plano/contrato/dados_06_processo.md`); tabela `ocorrencia`; grupos G14 e G22 (`plano/contrato/permissoes.md`)
- **Arquivos:** `src/pages/excecoes/Excecoes.tsx`, `src/features/inicio/components/TabelaExcecoes.tsx`, `src/features/inicio/components/PainelOrientacao.tsx`, `src/features/inicio/components/DialogoResolverAlerta.tsx`, `src/features/inicio/hooks/useExcecoes.ts`, `src/features/inicio/hooks/useResolverAlerta.ts`, `src/features/inicio/hooks/useAtribuirOcorrencia.ts`, `src/features/inicio/schemas/resolverAlerta.ts`, `src/locales/pt/inicio.json`, `src/features/inicio/__tests__/TabelaExcecoes.test.tsx`

**Correções das simulações (valem sobre o texto abaixo)**
- Os contadores abrem `/processos/lista` com `macrofase` ou `etapa`. `ocorrencia` chega pelo Realtime: dispense a repetição a cada 60 segundos.
- Atribuir, adiar e converter em ocorrência **funcionam**: `atribuir_alerta`, `adiar_alerta` e `converter_alerta_em_ocorrencia` (E191). Não deixe os botões desabilitados.

**O que fazer**
1. `useExcecoes(estado)`: `useConsultaPaginada` (E304) sobre `vw_excecoes`, com os filtros no servidor. `Excecoes.tsx` substitui a página provisória.
2. `TabelaExcecoes` sobre a `TabelaDados`, com `tela="/excecoes"`. Colunas: severidade, origem (alerta ou ocorrência), tipo, título, processo (código com ligação), idade, responsável e situação. Filtros na URL: `severidade` (múltipla), `origem`, `tipo`, `processo`, `responsavel` (com a opção "Eu" do `SeletorUsuario`) e `situacao`. Ordem padrão: a mais grave e a mais antiga primeiro.
3. Agrupamento, pelo parâmetro `agrupar`: nenhum, processo, severidade, tipo ou responsável. A consulta ordena primeiro pelo campo do grupo, e a tabela põe uma linha de cabeçalho de grupo, com a contagem da página, que abre e fecha.
4. Clicar em uma linha abre o `PainelOrientacao`, em painel lateral (gaveta em tela estreita): título, mensagem, dados da exceção, a seção "O que fazer" com a orientação da regra (`regra_alerta.orientacao_md`, que a visão traz; desenhada pelo `LeitorMarkdown`), a ligação para o processo e quem reconheceu, quando houver.
5. Ações de linha de alerta: "Reconhecer" (`useReconhecerAlerta` da E321) e "Resolver". "Resolver" abre o `DialogoResolverAlerta`, com uma nota obrigatória de 10 caracteres ou mais, e chama `resolver_alerta(alerta_id, resolucao)`.
6. Ações "Atribuir", "Adiar com motivo" e "Converter em ocorrência" para alerta: o contrato não traz função para elas, e `alerta` só muda por função (G22). Ponha os três itens no menu de ações, desabilitados, com a dica "Aguardando função no banco", e registre em `PROGRESSO.md`, em "Decisões pendentes do dono" (ver Lacunas).
7. Ações de linha de ocorrência: "Atribuir", que grava `ocorrencia.responsavel_id` com o `SeletorUsuario` (permitido a comprador, coordenador, administrador e assistente, G14); e "Abrir", que leva a `/processos/:id/riscos`, onde a ocorrência é tratada e encerrada (E372).
8. Ação em lote: "Reconhecer selecionados" chama `reconhecer_alerta` uma vez por alerta marcado e informa quantos deram certo e quantos falharam, com o motivo.
9. Ligue o tempo real em `alerta` (invalida a lista) e escreva os testes: filtros na URL; agrupamento; painel de orientação; reconhecer; resolver sem nota recusado e com nota aceito; itens desabilitados; atribuir ocorrência por papel; lote com uma falha.

**Detalhes que não podem faltar**
- Papéis: todos leem. Reconhecer e resolver passam pelas funções, que conferem o papel de novo; a tela mostra o motivo da recusa.
- Alerta resolvido sai da lista (a visão só traz abertos), com o aviso "Alerta resolvido". A nota fica em `alerta.resolucao`.
- `ocorrencia` não está publicada no Realtime: a lista também se refaz a cada 60 segundos e quando a aba volta a ter foco.
- A tela não tem exportação: o contrato de `/excecoes` não pede. Não ligue `exportavel`.
- Frase de vazio: "Nenhuma exceção aberta." com o botão "Ver processos", para `/processos`. Com filtro ativo e sem resultado: "Nenhuma exceção com esses filtros." e "Limpar filtros".
- `/excecoes?severidade=critica` é o destino do contador "alertas críticos" do painel: o filtro tem de abrir já aplicado.
- A severidade aparece com ícone e texto. A ordem por severidade usa a coluna de ordem da visão; se não houver, registre em "Achados" e ordene pela idade.
- O leitor vê a lista e o painel de orientação, sem ações.

**Pronto quando**
- [ ] `/excecoes?severidade=critica&agrupar=processo` abre filtrada e agrupada, e o endereço copiado reproduz a mesma lista
- [ ] Resolver com nota de 5 caracteres é recusado no campo; com nota válida, a linha sai da lista e `select status, resolucao from alerta where id = '<id>';` mostra `resolvido` e a nota
- [ ] O painel lateral mostra a orientação da regra em markdown
- [ ] "Atribuir", "Adiar com motivo" e "Converter em ocorrência" aparecem desabilitados nas linhas de alerta
- [ ] Atribuir responsável a uma ocorrência grava `responsavel_id`; para `viewer` a ação não existe
- [ ] Reconhecer em lote com um alerta que falha informa "N reconhecidos, 1 com erro"

**Como verificar**
`npm run test -- src/features/inicio` verde. No banco local, com o usuário coordenador (se a lista vier vazia, rode `select rotina_avaliar_alertas();` para gerar os alertas dos dados de demonstração): `select count(*) from vw_excecoes;` é igual ao total que a paginação mostra sem filtro. Reconhecer um alerta e resolver outro pela tela e conferir: `select status, count(*) from alerta group by 1;`.

**Não fazer**
- Não criar função, coluna nem gravação direta em `alerta` para atribuir, adiar ou converter.
- Não encerrar ocorrência aqui (E372) nem editar regra de alerta (E451).
- Não criar a tela `/ocorrencias` (E350).

### E325 — Criar a tela de pendências
- **Fase:** F20 · **Tipo:** tela
- **Depende de:** E115, E126, E170, E191, E194, E300, E303, E310, E313, E324
- **Contrato:** tela `/pendencias`, componente `ListaPendencias` (`plano/contrato/telas_1_acesso_inicio_processos.md`); visão `vw_minhas_pendencias` e função `marcar_checklist_item` (`plano/contrato/dados_11_visoes_e_funcoes.md`); domínio `status_checklist` (`plano/contrato/dados_06_processo.md`)
- **Arquivos:** `src/pages/pendencias/Pendencias.tsx`, `src/features/inicio/components/ListaPendencias.tsx`, `src/features/inicio/components/ItemPendencia.tsx`, `src/features/inicio/hooks/useMinhasPendencias.ts`, `src/features/inicio/hooks/useMarcarChecklistItem.ts`, `src/features/inicio/destinoDaPendencia.ts`, `src/features/inicio/agruparPorPrazo.ts`, `src/locales/pt/inicio.json`, `src/features/inicio/__tests__/ListaPendencias.test.tsx`

**Correções das simulações (valem sobre o texto abaixo)**
- Entra também a próxima ação de fornecedor vencida.

**O que fazer**
1. `useMinhasPendencias(filtros)`: lê `vw_minhas_pendencias` (a visão já filtra pelo usuário atual), ordenada pelo prazo, 50 linhas por vez, com "Carregar mais" pedindo o intervalo seguinte ao servidor. Filtros na URL: `tipo`, `processo` e `q`.
2. `agruparPorPrazo.ts`, função pura: separa as linhas em "Vencidas", "Hoje", "Esta semana" e "Depois". Linha sem prazo vai para "Depois".
3. `ListaPendencias`: os quatro grupos, nessa ordem, cada um com cabeçalho e contagem, que abre e fecha. Grupo sem linha não aparece.
4. `ItemPendencia`: ícone do tipo, título, código do processo, prazo, dias restantes e as ações da linha.
5. `destinoDaPendencia.ts`: um destino para cada tipo que a visão devolve (os valores da coluna de tipo são os da migração da E194): item de lista de verificação → `/processos/:id/checklist?item=<id>`; documento a conferir → `/processos/:id/documentos`; pagamento a liberar → `/processos/:id/financeiro`; despesa a aprovar → `/financeiro/despesas`; numerário a aprovar → `/financeiro/numerarios`; nome a resolver → `/inteligencia/deduplicacao`; alerta atribuído → `/excecoes`.
6. Ação "Abrir", em toda linha: navega para o destino da linha.
7. Ação "Concluir", só em item de lista de verificação: `useMarcarChecklistItem` chama `marcar_checklist_item(item_id, 'feito', observacao, anexo_id)`, com observação opcional. Depois, o aviso "Concluído", com "Desfazer" por 5 segundos, que chama a mesma função com `'pendente'`.
8. Ação "Dispensar com motivo", só em item de lista de verificação: `DialogoDeConfirmacao` com `pedirMotivo` e chamada a `marcar_checklist_item(item_id, 'dispensado', <motivo>, null)`.
9. Ligue o tempo real em `processo_checklist_item` e em `alerta` (invalida a lista) e escreva os testes: agrupamento por prazo com datas fixas; destino de cada tipo; concluir e desfazer; dispensar sem motivo recusado; ações ausentes nos outros tipos; "Carregar mais".

**Detalhes que não podem faltar**
- Papéis: todos. Cada pessoa vê só o que é dela ou do papel dela: a regra está na visão, e a tela não filtra por usuário.
- "Concluir" e "Dispensar" não existem para pagamento, despesa, numerário, documento, nome e alerta: essas pendências se resolvem na tela própria, com as travas dela. A linha só oferece "Abrir".
- Dispensar item obrigatório exige motivo (a função recusa sem ele). A tela pede motivo em toda dispensa e o envia no argumento `observacao`.
- Se a função recusar a conclusão (item que só fecha por documento, por pagamento ou por aprovação), mostre a mensagem dela e mantenha o item na lista.
- "Hoje" e "Esta semana" seguem o fuso do navegador; a semana termina no domingo. Prazo é coluna `date`: compare sem passar por fuso.
- Frase de vazio: "Nada pendente com você." com a ligação "Ver exceções", para `/excecoes`.
- A rota de destino pode não aceitar o papel do usuário (por exemplo, `/financeiro/despesas`): nesse caso a linha não deveria existir para ele; se existir, "Abrir" cai no `EstadoSemPermissao`, e o caso vai para "Achados".

**Pronto quando**
- [ ] Linhas com prazo de ontem, de hoje, de daqui a 3 dias e de daqui a 20 dias caem nos quatro grupos certos (teste com data fixa)
- [ ] Concluir um item tira a linha, e `select status, feito_por from processo_checklist_item where id = '<id>';` mostra `feito` e o usuário
- [ ] "Desfazer" devolve o item para `pendente`
- [ ] Dispensar sem motivo é recusado no diálogo; com motivo, grava `dispensado`
- [ ] Linha de despesa a aprovar só tem "Abrir", que leva a `/financeiro/despesas`
- [ ] "Abrir" em item de lista de verificação leva a `/processos/<id>/checklist?item=<id>`

**Como verificar**
`npm run test -- src/features/inicio` verde. No banco local, com o usuário comprador responsável por um processo de demonstração: `select count(*) from vw_minhas_pendencias;` (rodado com a sessão dele, pela tela ou pelo cliente) é igual ao total da tela. Concluir um item e conferir a linha em `processo_checklist_item`.

**Não fazer**
- Não aprovar despesa, numerário ou pagamento a partir desta tela.
- Não criar a aba Lista de verificação do processo (E373).
- Não filtrar por usuário no navegador.

### E326 — Ligar o módulo de tarefas do kit
- **Fase:** F20 · **Tipo:** tela
- **Depende de:** E020, E021, E023, E294, E295, E296, E297, E300, E301, E302
- **Contrato:** tela `/tarefas`, componente `TasksModule` (`plano/contrato/telas_1_acesso_inicio_processos.md`); tabelas `tarefas`, `tarefa_quadros`, `tarefa_colunas` e `regras_tarefa` e tabela `acesso_usuario` (`plano/contrato/dados_01_base_e_transversais.md`, parte A.2); `pesquisa/08_padroes_do_ecossistema.md`, seções 4.1, 4.4 e 9.2
- **Arquivos:** `src/features/tarefas/registrarTarefas.ts`, `src/features/tarefas/useUsuarioTarefasId.ts`, `src/features/tarefas/components/AvisoSemVinculo.tsx`, `src/pages/tarefas/Tarefas.tsx`, `src/locales/pt/tarefas.json`, `src/features/tarefas/__tests__/registrarTarefas.test.ts`, `src/pages/tarefas/Tarefas.test.tsx`

**O que fazer**
1. Confira a cópia do kit: `node scripts/check-promo-tarefas.mjs` termina com 0, e `.promo-tarefas.lock` mostra a versão instalada na E020.
2. Crie `registrarTarefas.ts`, adaptado de `SUP:src/features/tarefas/registrarTarefas.ts`: `registrarAdaptadorTarefas({ fonte: criarFonteTarefas(supabase, { sistema: 'comex' }), useUsuarioId: useUsuarioTarefasId, regras, robos, avisos })`, com `regras`, `robos` e `avisos` criados por `criarFonteDeRegras`, `criarFonteDeRobos` e `criarFonteDeAvisos`, como no molde. Tudo importado de `@/vendor/promo-tarefas`. Troque `'supply'` por `'comex'` e tire o que for próprio do Supply.
3. Crie `useUsuarioTarefasId.ts`, copiado de `SUP:src/features/tarefas/useUsuarioTarefasId.ts`: lê `acesso_usuario.colaborador_id` da linha em que `auth_user_id` é o usuário atual. Sem vínculo, devolve `''`.
4. Chame o registro uma vez só, no mesmo ponto em que o molde chama (veja no molde quem importa `registrarTarefas`).
5. Monte `Tarefas.tsx` no lugar da página provisória, como `SUP:src/pages/tarefas/Tarefas.tsx`: desenha `<TasksModule />`. Acima dele, `AvisoSemVinculo`, quando `useUsuarioTarefasId()` devolve `''`.
6. `AvisoSemVinculo`: "Sua conta ainda não está ligada ao cadastro de pessoas da empresa. Sem esse vínculo, o quadro de tarefas fica vazio. Peça ao administrador."
7. Confira o que a E301 e a E302 já deixaram: a rota `/tarefas` com `ROLES_TODOS` em `papeisPorRota.ts`, a linha em `AppRoutes.tsx` e o item "Tarefas" no módulo Início do menu.
8. Confira os pedidos do kit ao hospedeiro: componentes do shadcn listados no `README.md` do kit e `cn` em `@/lib/utils` (E296), variáveis CSS de tokens (E296), exclusão dos testes do kit em `tsconfig.app.json` (E297) e `@hello-pangea/dnd` instalado (E295).
9. Escreva os testes do hospedeiro, com o kit simulado: o registro acontece uma vez, com `sistema: 'comex'`; a página desenha o `TasksModule`; o aviso aparece sem vínculo e some com vínculo.

**Detalhes que não podem faltar**
- Nenhum arquivo de `src/vendor/promo-tarefas/` é editado. Se faltar algo no kit, abra PR no repositório do kit (`Promo_Tarefas_Integra-o_Sistemas`), deixe aberta para o dono e registre em `PROGRESSO.md`.
- `responsavel_id` de tarefa é a pessoa do Departamento Pessoal (`acesso_usuario.colaborador_id`), não o login. Sem o vínculo, a tela fica vazia até o Departamento Pessoal preencher: por isso o aviso.
- O quadro é o "Importação", criado na E023. O kit usa `?quadro=<slug>` na URL e tem os modos quadro, lista e agenda; nada disso é reescrito aqui.
- As tarefas nascem das regras de `regras_tarefa` (E294), ligadas aos eventos do processo, e de pedido manual feito pela tela do kit. Esta etapa não cria tarefa por função própria.
- O quadro do kit arrasta com `@hello-pangea/dnd`; o Kanban de processos (F21) usa `@dnd-kit`. São quadros diferentes: não troque a biblioteca de um pelo do outro.
- Quem vê cada quadro é a RLS do kit. A tela não filtra tarefa por papel.
- O kit pede `date-fns` 3 e `framer-motion` 12; estão instalados 4.4.0 e 15, e a compatibilidade está marcada NÃO VERIFICADO na pesquisa 08. Abra os três modos e o painel lateral de uma tarefa e escreva o resultado na PR. Se quebrar, pare e registre.
- O kit usa os tokens de cor do hospedeiro: não sobrescreva classe do kit.

**Pronto quando**
- [ ] `/tarefas` mostra o quadro "Importação" com as colunas criadas na E023
- [ ] Criar uma tarefa manual, arrastar para outra coluna e abrir o painel lateral funcionam; os modos lista e agenda abrem
- [ ] `node scripts/check-promo-tarefas.mjs` termina com 0, e `git status --short src/vendor` não lista nada
- [ ] Usuário sem linha em `acesso_usuario` vê o `AvisoSemVinculo`
- [ ] O adaptador é registrado uma vez, com `sistema: 'comex'` (teste)
- [ ] O resultado da prova de compatibilidade com `date-fns` 4 e `framer-motion` 15 está na PR

**Como verificar**
```
node scripts/check-promo-tarefas.mjs; echo $?
npm run test -- src/features/tarefas src/pages/tarefas
npm run typecheck && npm run build
```
Roteiro no banco local, com um usuário das sementes que tenha linha em `acesso_usuario`: abrir `/tarefas`, criar uma tarefa manual e arrastar de coluna. Depois: `select sistema, status, count(*) from tarefas group by 1, 2;` devolve a linha de `comex`.

**Não fazer**
- Não editar, copiar para fora nem reescrever componente do kit.
- Não criar regra de tarefa nem quadro (E023 e E294).
- Não usar o `TasksModule` como Kanban de processos (F21).

### E327 — Criar as telas de notificações e de busca
- **Fase:** F20 · **Tipo:** tela
- **Depende de:** E027, E126, E193, E300, E303, E310, E311, E313
- **Contrato:** telas `/notificacoes` (dados e ações) e `/busca` (componentes `PaletaDeComandos` e `ResultadosAgrupados`), em `plano/contrato/telas_1_acesso_inicio_processos.md`; tabelas `notifications` e `notification_preferences` (`plano/contrato/dados_01_base_e_transversais.md`, parte A.1); função `busca_global` (`plano/contrato/dados_11_visoes_e_funcoes.md`)
- **Arquivos:** `src/pages/notificacoes/Notificacoes.tsx`, `src/pages/busca/Busca.tsx`, `src/features/inicio/components/ListaNotificacoes.tsx`, `src/locales/pt/notificacoes.json`, `src/locales/pt/busca.json`, `src/pages/notificacoes/Notificacoes.test.tsx`, `src/pages/busca/Busca.test.tsx`

**O que fazer**
1. `Notificacoes.tsx`, no lugar da página provisória: lista das notificações do usuário, com `useNotificacoes` (E310), da mais recente para a mais antiga, 30 por página, pedidas ao servidor.
2. `ListaNotificacoes`: agrupa as linhas da página por dia ("Hoje", "Ontem" e a data) e desenha cada uma com o `ItemDeNotificacao` da E310.
3. Filtros na URL: `tipo` (os tipos que a tabela do molde tiver) e `lidas` (`todas` ou `nao-lidas`).
4. Ações: "Marcar como lida" em cada item; "Marcar todas como lidas", com `DialogoDeConfirmacao` quando forem mais de 20; e "Preferências", que leva a `/perfil#notificacoes`.
5. Notificação nova entra no topo sem recarregar, pela invalidação da E310.
6. `Busca.tsx`, no lugar da página provisória: campo de busca com o termo em `?q=`, e os resultados de `useBuscaGlobal(q)` (E311) em `ResultadosAgrupados`, sem limite por grupo, com a contagem de cada grupo e o filtro por tipo em `?tipo=`. Enter em um resultado navega para a `rota` dele.
7. `/busca` sem termo mostra a instrução "Busque por código do processo, BL, contêiner, número da declaração, fornecedor, produto, NCM ou termo do glossário." e a dica "Ctrl+K abre a busca em qualquer tela."
8. Escreva os testes: filtros de notificação na URL; marcar uma; marcar todas com confirmação; notificação nova pelo canal simulado; busca com termo curto sem consulta; resultados em grupos; filtro por tipo; navegação.

**Detalhes que não podem faltar**
- O contrato não nomeia componente para a lista de `/notificacoes` (ver Lacunas): a página usa o `ItemDeNotificacao` da fundação e a `ListaNotificacoes` desta etapa.
- Cada pessoa lê e marca só as próprias notificações (política copiada do molde na E027). Marcar como lida não apaga.
- Os nomes de coluna de `notifications` (lida, tipo, destino) são os de `types.ts`.
- Frases de vazio: "Nenhuma notificação." e, com o filtro de não lidas, "Nenhuma notificação não lida."; na busca, "Nada encontrado para <termo>. Tente o código do processo, o BL ou o contêiner."
- Termo com menos de 2 caracteres não consulta. `/busca` e a paleta usam a mesma consulta e o mesmo cache.
- `busca_global` não pagina: a tela mostra o que a função devolve. Se a função tiver limite de linhas e ele for atingido, mostre "Refine o termo para ver mais resultados."
- A `rota` de cada resultado é validada como caminho interno, como na E311.
- Papéis: todos, nas duas telas. A busca respeita o RLS dentro da função.

**Pronto quando**
- [ ] `/notificacoes?lidas=nao-lidas` mostra só as não lidas, e o contador do sino bate com o total
- [ ] "Marcar todas como lidas" zera o contador do sino sem recarregar
- [ ] Inserir uma notificação para o usuário no banco faz a linha aparecer no topo, sem recarregar
- [ ] `/busca?q=IMP` mostra os processos de demonstração em um grupo, com a contagem
- [ ] `/busca?q=a` não chama `busca_global`
- [ ] Enter em um resultado abre a rota dele

**Como verificar**
`npm run test -- src/pages/notificacoes src/pages/busca` verde. No banco local: `select count(*) from busca_global('IMP');` é igual ao total de resultados de `/busca?q=IMP` para o mesmo usuário. Depois de "Marcar todas como lidas", a consulta das não lidas do usuário em `notifications` (pela coluna de leitura do molde) devolve zero.

**Não fazer**
- Não criar as preferências de notificação (E328).
- Não criar notificação pela tela nem apagar notificação.
- Não buscar em tabela direto: só por `busca_global`.

### E328 — Criar a tela de conta do usuário
- **Fase:** F20 · **Tipo:** tela
- **Depende de:** E019, E027, E037, E270, E296, E300, E303, E305, E309, E310
- **Contrato:** tela `/perfil`, componentes `DadosPessoais`, `PreferenciasNotificacao` e `PreferenciasDeTela` (`plano/contrato/telas_3_financeiro_simuladores_cadastros.md`); tabelas `profiles` e `notification_preferences` (`plano/contrato/dados_01_base_e_transversais.md`, parte A.1) e `preferencia_usuario` (parte B); grupo G25 (`plano/contrato/permissoes.md`)
- **Arquivos:** `src/pages/perfil/Perfil.tsx`, `src/features/config/components/DadosPessoais.tsx`, `src/features/config/components/PreferenciasNotificacao.tsx`, `src/features/config/components/PreferenciasDeTela.tsx`, `src/features/config/hooks/useMeuPerfil.ts`, `src/features/config/hooks/usePreferenciasDeNotificacao.ts`, `src/features/config/schemas/dadosPessoais.ts`, `src/locales/pt/config.json`, `src/features/config/__tests__/Perfil.test.tsx`

**O que fazer**
1. `Perfil.tsx`, no lugar da página provisória: três seções com âncora, `#dados`, `#notificacoes` e `#tela`.
2. `useMeuPerfil()`: lê a linha de `profiles` do usuário e grava as colunas editáveis. `schemas/dadosPessoais.ts`: `full_name` obrigatório, `display_name` opcional e `phone` opcional, com 10 ou 11 dígitos.
3. `DadosPessoais`: `Formulario` (E305) com nome completo, nome de exibição e telefone, e o botão "Salvar", com o aviso "Dados gravados". Só para leitura: e-mail, papéis por extenso (`ROTULO_DO_PAPEL`), empresas e a empresa atual.
4. `usePreferenciasDeNotificacao()`: lê e grava `notification_preferences` do usuário. As colunas e os tipos de notificação são os do molde (E027): use os nomes de `types.ts`.
5. `PreferenciasNotificacao`: grade com uma linha por tipo de notificação e uma coluna por canal (sistema, e-mail e WhatsApp), com uma chave em cada cruzamento. Abaixo, a chave "Receber o resumo diário (dias úteis, às 7h30)".
6. A chave do resumo diário grava em `preferencia_usuario`, pela `usePreferencia` da E309, a chave `resumo_diario_hora`: valor `"07:30"` quando ligada e `"desligado"` quando desligada.
7. `PreferenciasDeTela`: tema (claro, escuro ou sistema), densidade (confortável ou compacta) e visão inicial de processos (kanban, lista, calendário, linha do tempo ou mapa), pelas chaves `tema`, `densidade` e `visao_inicial_processos` da E309. A mudança vale na hora.
8. As preferências gravam ao mudar, com o aviso "Preferência gravada" e a ação "Desfazer". Os dados pessoais gravam só pelo botão.
9. Escreva os testes: salvar dados pessoais; telefone inválido recusado; ligar e desligar um canal; resumo diário gravando a chave; trocar o tema aplicando a classe `dark`; erro ao gravar preferência desfazendo a mudança.

**Detalhes que não podem faltar**
- O usuário altera só a própria linha: RLS do molde em `profiles` e em `notification_preferences`, e G25 em `preferencia_usuario`.
- E-mail e papéis não são editáveis aqui: papel muda em `/config/usuarios` (E453).
- `profiles.preferred_locale` não aparece: o sistema é só em português.
- A rotina `resumo-diario` (E270) tem um horário só, dias úteis às 7h30: por isso a tela oferece ligar e desligar, e não a escolha de hora. O contrato não nomeia a chave que desliga o resumo (ver Lacunas): o valor `"desligado"` em `resumo_diario_hora` é a convenção desta etapa, e a E270 precisa ler a mesma chave.
- O canal WhatsApp chega pelo Zapp ao cadastro de colaborador da pessoa, não ao telefone digitado aqui: escreva isso no texto de ajuda da coluna.
- O contrato de `/perfil` não tem troca de senha: não crie. Quem quer trocar usa "Esqueci minha senha" em `/entrar`.
- `/perfil#notificacoes` é o destino do botão "Preferências" de `/notificacoes`: a âncora tem de rolar até a seção e pôr o foco no título dela.
- A visão inicial de processos é lida pela F21 para decidir o que `/processos` abre; aqui só se grava.

**Pronto quando**
- [ ] Alterar o nome de exibição e salvar muda o nome no `MenuDoUsuario` sem recarregar
- [ ] Telefone com 9 dígitos é recusado com a mensagem do campo
- [ ] Desligar o canal e-mail de um tipo grava em `notification_preferences`, e a tela recarregada mostra a chave desligada
- [ ] Desligar o resumo diário grava `resumo_diario_hora` com `"desligado"`
- [ ] Trocar o tema para escuro aplica na hora e grava `tema` em `preferencia_usuario`
- [ ] `/perfil#notificacoes` abre com a seção de notificações visível

**Como verificar**
`npm run test -- src/features/config` verde. No banco local, depois de mexer na tela com o usuário assistente das sementes: `select chave, valor from preferencia_usuario where usuario_id = '<id>' order by chave;` mostra `densidade`, `resumo_diario_hora`, `tema` e `visao_inicial_processos` com os valores escolhidos; `select full_name, display_name, phone from profiles where user_id = '<id>';` mostra os dados gravados.

**Não fazer**
- Não criar troca de senha, de e-mail nem de papel.
- Não criar envio de foto de perfil (o contrato não pede, e não há bucket para isso).
- Não criar seletor de idioma.

## Anotações de quem escreveu a fase

Pontos vistos durante a escrita. Boa parte foi decidida depois em `plano/contrato/`; onde houver resposta lá ou em `regras_complementares.md`, ela vale. O que não tiver resposta, o executor relata na PR.

- E318, E319 e E327: o contrato não nomeia componentes para `/recuperar-senha`, `/definir-senha`, `/sem-acesso`, `/nao-encontrada` e `/notificacoes`; as etapas usam a página e os componentes da fundação.
- E320: a tela `/` cita `painel_indicadores(periodo)`, e a função do contrato é `painel_indicadores(inicio date, fim date)`; o formato do JSON devolvido não está no contrato. A E322 supõe que ele traz os processos por etapa.
- E320: os contadores "licenças pendentes" e "exigências abertas" não têm tela de lista no contrato para onde levar ("clicar em contador abre a lista já filtrada"); adotei `/processos/calendario` filtrado pelo tipo de prazo. Os contadores "em produção", "em trânsito", "no porto" e "em despacho" pedem filtro por macrofase e por etapa em `/processos/lista`, que a tela do contrato não lista entre os filtros.
- E320, E321, E324 e E325: o contrato descreve `vw_painel_contadores`, `vw_excecoes`, `vw_processo_prazos`, `vw_pagamento_agenda`, `vw_conteiner_free_time` e `vw_minhas_pendencias` em texto, sem a lista de colunas, sem os valores da coluna de tipo e sem coluna de ordem da severidade.
- E320 e E324: o contrato pede contadores e exceções atualizados por Realtime, mas `ocorrencia` não está entre as tabelas publicadas (E126); mudança só em ocorrência não chega ao vivo.
- E321: o contrato não diz quais papéis podem reconhecer e resolver alerta (G22 diz só "por função").
- E322: a linha "Dados" da tela `/` não cita a origem de `MiniMapaEmbarques`, de `CotacaoMoedas` nem de `GraficoProcessosPorEtapa`; usei `vw_embarque_rastreio`, `cotacao_moeda` e `painel_indicadores`.
- E323: o contrato não define quando o painel é "vazio" nem como se marca cada passo como feito; adotei "nenhum processo" e "existe linha na tabela".
- E324: faltam funções para atribuir alerta, adiar alerta com motivo e converter alerta em ocorrência; `alerta` só é alterado por função (G22) e o contrato só traz `reconhecer_alerta` e `resolver_alerta`. Também não há coluna para a data até a qual o alerta fica adiado.
- E326: a pesquisa 08 (seção 9.2) cita `criarFonteDeRegras`, `criarFonteDeRobos` e `criarFonteDeAvisos` sem os argumentos; a etapa manda copiar do arquivo do molde.
- E328: a tela `/perfil` não tem linha "Dados", não prevê troca de senha e não há chave nomeada em `preferencia_usuario` para desligar o resumo diário (o contrato cita só `resumo_diario_hora`, e a rotina tem horário único).
