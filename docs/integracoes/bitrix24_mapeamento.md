# Bitrix24 — mapa de dependências e substituição

O dono mandou substituir o Bitrix24 pelos sistemas do ecossistema. Este documento
guarda a varredura de tudo o que hoje depende dele, para que nada seja desligado
antes de o substituto estar no ar, e para que nenhuma funcionalidade nova nasça
dependendo dele.

## Método

Varredura do repositório inteiro (excluindo `node_modules` e `.git`) por
`bitrix`, `Bitrix24` e `b24`. Resultado: **10 arquivos** citam o Bitrix, todos
como **texto** (comentário, documentação ou teste), e **nenhum** chama a API do
Bitrix. Não há webhook, credencial, variável de ambiente, sincronização nem
chamada de rede para o Bitrix24 neste repositório.

## O que existe hoje

| Onde | O que diz | Natureza | Substituto |
| --- | --- | --- | --- |
| `docs/integracoes/kit_promo_tarefas.md` linha 193 | "o que amarra os sistemas hoje é o id do Bitrix24, que vai ser desligado — esta é a substituição" | documentação | `chave_mestra` (E025) e `vinculo_externo` (E039): cada sistema guarda a chave do dono no formato `<sistema>_<entidade>_id` (`singu_fornecedor_id`, `gifts_produto_id`, `dp_colaborador_id`) |
| `supabase/migrations/20261228175000_kit_chaves_mestras.sql` linhas 10 e 25 | mesmo texto do kit | comentário | idem — o catálogo das nove entidades e a declaração de alvo já existem; as tabelas do Comex se declaram ao nascer |
| `supabase/promo-tarefas/modelo_chaves_mestras.sql` linha 8 | mesmo texto do kit | cópia do kit | idem |
| `supabase/migrations/20261228173000_kit_eventos.sql` linha 20 | "21 chamadas Bitrix → n8n sem credencial e os webhooks de pagamento do n8n sem senha" — o legado que o barramento evita | comentário | `promo_eventos` (E022): toda entrega sai assinada por HMAC e todo recebedor recusa evento sem assinatura |
| `supabase/promo-tarefas/promo_eventos_modelo.sql` linha 9 | mesmo texto do kit | cópia do kit | idem |
| `supabase/migrations/20261228174000_kit_tarefas.sql` linha 3486 | "o Bitrix tinha ~300 robôs de estágio; aqui eles viram linhas, sem código" | comentário | `promo_tarefas` (E023): automação de estágio é dado (`automacao_estagio`), não código |
| `supabase/promo-tarefas/promo_tarefas_modelo.sql` linha 3473 | mesmo texto do kit | cópia do kit | idem |
| `supabase/functions/_shared/promo-tarefas/contrato.test.ts` linhas 243 e 248 | teste que **reprova** o id `bitrix_deal_id` no envelope `ids` | teste | a lista de ids do contrato é fechada: `bitrix_deal_id` não entra. O teste prova a proibição |
| `supabase/tests/vinculo_externo.test.sql` linhas 40 e 92 | usa `'bitrix24'` como texto de `vinculo_externo.sistema` | teste | `vinculo_externo.sistema` é `text` com CHECK de onze valores (supply, gifts, finance, singu, estoki, loggi, zapp, dp, logcomex, rastreio, portal_unico) e o enum `sistema_externo` tem os mesmos onze: **`bitrix24` não está no domínio**. O valor literal de um teste, dentro de transação revertida, não cria dependência e não sobrevive ao `rollback` |

## O que **não** existe neste repositório

Confirmado por varredura:

- nenhuma chamada HTTP, SDK, conector ou edge function que fale com o Bitrix24;
- nenhum webhook de entrada do Bitrix;
- nenhum `BITRIX_*` em `.env.example` nem em `supabase/functions/.env`;
- nenhum campo `bitrix_*` em tabela do Comex (o domínio de `vinculo_externo`
  fecha a porta para que alguém grave um);
- nenhuma sync, cron ou job que leia ou escreva no Bitrix24.

## Regra daqui para frente

1. **Nenhuma funcionalidade nova depende do Bitrix24.** A varredura do contrato
   (`plano/contrato/integracoes.md`) não tem uma única borda com o Bitrix: todas
   as 60 bordas são com Singu, Gifts, Finance, Supply, Zapp, DP, Estoki, Loggi,
   Logcomex, Rastreio, Portal Único, Correios, transportadoras e as plataformas
   chinesas.
2. Toda chave que hoje amarra os sistemas pelo id do Bitrix vira
   `<sistema>_<entidade>_id` em `vinculo_externo` ou coluna própria.
3. Toda automação de estágio que hoje é robô do Bitrix vira linha de
   `automacao_estagio` do kit `promo-tarefas`.
4. Todo webhook que hoje vai do Bitrix para o n8n sem credencial vira evento
   assinado do `promo_eventos`.
5. O nome `bitrix24` fica fora de `sistema_externo` e do CHECK de
   `vinculo_externo.sistema`: é a própria restrição que impede a dependência nova.

## Registro no progresso

Ver `PROGRESSO.md`, decisão D-54.

## Migração de dado

Nada a migrar **neste repositório**: o Comex não guarda dado do Bitrix. Os outros
sistemas do ecossistema (Supply, Gifts, Finance) têm o próprio mapeamento e a
própria migração, e este documento não se aplica a eles.

## Manutenção deste mapa

Ao fim de cada etapa, a varredura é repetida com:

```bash
grep -rIil "bitrix" --exclude-dir=node_modules --exclude-dir=.git .
```

Se aparecer arquivo novo, ele entra na tabela acima com o substituto indicado.
Enquanto a contagem for só de texto histórico e de teste que reprova o id, nada
depende do Bitrix24 para funcionar.
