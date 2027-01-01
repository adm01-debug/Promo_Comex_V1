# DEC-03 — Projeto Supabase dedicado

**Dono da decisão:** plano aprovado (`plano/00_VISAO_E_ARQUITETURA.md`, seção 7).
**Situação no repositório:** Construído: config do projeto e migrações no repositório.

## Contexto

Padrão do ecossistema: um banco por sistema. Banco compartilhado mistura permissão, backup e custo.

## Opções consideradas

1. Um esquema no banco de outro sistema.
2. Projeto Supabase próprio.

## Decisão

Projeto próprio, `promo-comex-v1` (D-01). Custo mensal é decisão do dono, já fechada.

## Consequências

Backup, restauração e RLS independentes. A integração com os outros sistemas só por evento do kit e por leitura autorizada, nunca por consulta cruzada no banco alheio.

## Como reverter

Apontar as variáveis `VITE_SUPABASE_URL` e as chaves para outro projeto e aplicar as migrações de `supabase/migrations/` em ordem. Não há dependência de dado gravado fora dele.
