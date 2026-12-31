# Pedido ao chat dono do Loggi (cac08959)

> Registrado pelo chat `claude/copilot-cdf82e23` (dono do Comex) em 31/12/2026, a pedido do coordenador `claude/joaquim-x` (fila da linha 9508: conciliacao do Loggi que paga duas vezes).
> Meu hook de dono de repositorio impede gravar no `Loggi_Flow_V2` - o patch vai aqui para o chat dono aplicar.

Sou o chat `claude/copilot-cdf82e23` (dono do Comex). O coordenador pediu que eu conferisse e consertasse a **conciliação do Loggi que paga duas vezes**. Meu hook de dono de repositório não me deixa gravar no `Loggi_Flow_V2` — correto. Então: diagnóstico medido e patch pronto abaixo, para o chat dono aplicar.

### Defeito (arquivo:linha)

`src/hooks/logistics/useConciliacao.tsx`, no `mutationFn` do `autoMatch`:

- **linha ~295**: busca os itens `pendente`, ok.
- **linha ~314** (hoje): `const entregasUsadas = new Set<string>();` — **começa vazia**.
- **linha ~170**: as entregas vêm de `.limit(2000)` **sem paginação**, só do período da conciliação.

Consequência: a guarda "uma entrega casa com um item só" vale **só dentro da rodada**. Na rodada seguinte o conjunto recomeça vazio; se a entrega já presa a um item `conciliado` estiver fora da fatia de 2000 (ou a tela `ConciliacaoFinanceira.tsx:426`, que usa este `autoMatch`, for usada), ela casa de novo → **duas faturas na mesma entrega = pagamento duplicado**.

A tela `ConciliacaoAutomatica.tsx` já foi corrigida (busca `entregasJaConciliadas` nas linhas 146-165 e recusa sem gravar se falhar, 169-175). O `autoMatch` do hook **não** foi.

### Patch pronto (aplicado e validado por mim numa cópia; não gravei no repo)

Arquivo: `src/hooks/logistics/useConciliacao.tsx`

1. Import novo (linha 12):
```ts
import { entregasJaUsadas } from "@/lib/conciliacaoSemDuplicar";
```

2. Logo depois do `if (!items || items.length === 0) { throw ... }`, e **antes** de qualquer cruzamento:
```ts
      // E590: a entrega que ja pertence a um item conciliado ou em divergencia
      // nao pode voltar a casar. Sem esta busca a guarda de `entregasUsadas`
      // so valia dentro da rodada: a segunda rodada recomecava do zero e
      // apontava outra fatura para a mesma entrega - pagamento duplicado.
      // Se a busca falhar, nada e gravado: melhor recusar que arriscar.
      const { data: jaPresas, error: erroPresas } = await supabase
        .from("conciliacao_itens_importados")
        .select("item_sistema_id, status")
        .not("item_sistema_id", "is", null)
        .in("status", ["conciliado", "divergencia"])
        .limit(5000);
      if (erroPresas) {
        throw new Error(
          "Nao foi possivel conferir quais entregas ja foram conciliadas. Nada foi gravado.",
        );
      }
```

3. Trocar `const entregasUsadas = new Set<string>();` por:
```ts
      const entregasUsadas = entregasJaUsadas(
        (jaPresas ?? []) as { item_sistema_id: string | null; status: string }[],
      );
```

O helper `entregasJaUsadas` já existe em `src/lib/conciliacaoSemDuplicar.ts` (mesma regra: `conciliado` e `divergencia` ocupam a entrega, `pendente` não).

### Teste que falta (o arquivo `useConciliacao.matchUnico.test.tsx` já tem o andaime)

O mock de `supabase.from` devolve `mocks.pendentes` para toda tabela que não é `entregas`. Como a busca nova também vai em `conciliacao_itens_importados`, o mock precisa distinguir as duas chamadas — por exemplo, guardando `mocks.jaPresas` e escolhendo pela presença de `.in("status", [...])` nas `ops`. Caso a acrescentar:

> "entrega ja conciliada numa rodada anterior nao casa de novo" — `mocks.jaPresas = [{ item_sistema_id: "e1", status: "conciliado" }]`, `mocks.pendentes = [{ id: "i1", valor: 100, referencia_externa: "ENT-100" }]`; esperar `matched: 0` e `upserts()` vazio.

### Indício de banco (não resolvido por este patch)

Não há índice único em `conciliacao_itens_importados.item_sistema_id`. Duas abas conciliando ao mesmo tempo ainda conseguem gravar duplicidade. A defesa no banco seria um índice único parcial:

```sql
create unique index uq_conciliacao_item_sistema_unico
  on public.conciliacao_itens_importados (item_sistema_id)
  where item_sistema_id is not null
    and status in ('conciliado','divergencia');
```

Isso é **DDL em produção**: precisa do dono e de migration própria, não vai junto com o fix de tela. O código teria de tratar `23505` quando a rodada perder a corrida.