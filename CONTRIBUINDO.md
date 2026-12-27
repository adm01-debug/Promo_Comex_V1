# Como contribuir

Regras de trabalho de quem executa as 500 etapas de `plano/`. Valem junto com `plano/README.md`, que é a fonte principal; se este arquivo e o plano divergirem, vale o plano.

## Branch

- Padrão: `claude/<tipo>-<slug>-<AAMMDD-HHMM>`. Troque `claude` pelo nome do agente executor se o dono definir outro.
- Exemplo válido: `claude/feat-f00-estrutura-261227-1607`.
- Sempre a partir de `main` atualizado (`git fetch origin && git switch -c <branch> origin/main`).
- Tipos: `fix`, `feat`, `chore`, `ci`.
- Nunca commit em `main`. Só escrever em branch criada na própria sessão; branch de outro agente é somente leitura.

## Commit

- Em português, formato `<tipo>(<escopo>): <assunto>`.
- Exemplo válido: `feat(f00): estrutura de pastas, gitignore, editorconfig e gitattributes (E002)`.
- Assunto com 10 caracteres ou mais e sem ponto final.
- Documentação e teste usam `chore`; fluxo do GitHub usa `ci`.
- De preferência um commit atômico por etapa.

## PR

- Uma etapa, ou um grupo pequeno de etapas da mesma fase, por PR.
- Mescla por squash; apagar a branch depois da mescla.
- Corpo com a causa e com a evidência do que foi verificado (a saída dos comandos de "Como verificar" da etapa).
- Título = o que muda, não o número da etapa.

## Fica aberta para o dono, sem mesclar

- Migração a aplicar em banco de produção.
- Arquivo em `.github/`.
- Segredo.
- Infraestrutura.
- Custo.
- Exclusão de dado.
- Mudança em outro repositório do ecossistema.
- Conflito com PR de outro agente.

## Regras fixas

1. Uma etapa por vez, na ordem de "Depende de".
2. O contrato é a fonte da verdade. Conflito entre etapa e contrato: vale o contrato, e a divergência é registrada na PR.
3. O molde (`Promo_Supply_V2`) e o kit (`promo-tarefas`) vencem em convenção técnica; divergência vai na PR.
4. Nunca escrever nos repositórios do molde e do kit.
5. Nenhum segredo no repositório: só `.env.example` com nomes.
6. Evidência sempre real: comando e resultado. Nunca escrever "testado" sem ter rodado.
7. Diff mínimo: não reformatar, não renomear e não "melhorar" o que a etapa não pede.
8. Achado fora do escopo vai para "Achados" em `PROGRESSO.md` e não é consertado.
9. Não contornar regra quando travar: registrar o erro exato, avisar o dono e parar.

## Como marcar uma etapa

Na mesma PR da etapa:

1. Conferir uma a uma as caixas de "Pronto quando".
2. Colar na PR a saída dos comandos de "Como verificar".
3. Acrescentar a linha da etapa em `PROGRESSO.md`.
4. Marcar a caixa em `plano/CHECKLIST.md`.
