# DEC-02 — Molde `Promo_Supply_V2` e kit do ecossistema

**Dono da decisão:** plano aprovado (`plano/00_VISAO_E_ARQUITETURA.md`, seção 7).
**Situação no repositório:** Construído: molde, kit e bordas instalados.

## Contexto

Os outros sistemas da empresa nasceram do mesmo molde e do mesmo kit: mesmo padrão de banco, mesma autenticação, mesmo barramento de eventos. Nascer diferente obrigaria a reescrever integração em cada sistema.

## Opções consideradas

1. Começar do zero, com as próprias convenções.
2. Copiar o molde  e o kit do ecossistema.

## Decisão

Molde e kit. O que o molde não tinha para comércio exterior foi acrescentado como tabela, função ou visão do Comex, sem alterar o kit.

## Consequências

Autorização, perfis, notificações, observabilidade e auditoria já vêm prontos e testados. A cópia do kit em `src/vendor/promo-tarefas/` e os modelos não se editam: mudança no kit é PR no repositório do kit (E292). O preço é carregar tabela do molde com nome genérico (`tenants`, `user_roles`).

## Como reverter

Voltar ao molde original é trocar os arquivos de `src/vendor` e as migrações do kit; nenhuma tabela de negócio do Comex depende do nome interno do kit.
