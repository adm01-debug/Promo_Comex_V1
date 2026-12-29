# Dado sensível no Comex

Regra única, que vale para todo mundo: **o que identifica ou move dinheiro de alguém não é
dado comum.** Conta bancária, token de link público, segredo de integração e anexo pessoal
seguem as regras abaixo. As etapas E075, E182, E205, E409 e qualquer tabela futura obedecem.

## Conta bancária

1. A conta fica **só** em `fornecedor_dado_bancario`, na coluna `conta`, sempre cifrada. Nunca
   em `pedido`, `pagamento`, `processo`, log, coluna de cópia, chave estrangeira, JSON ou
   qualquer tabela de processo.
2. Quem cifra é `propor_dado_bancario` (E075), chamando `public.cifrar_conta` (E029). Quem
   decifra é **só** `fornecedor_dado_bancario_ler` (E182), chamando `public.decifrar_conta`.
   Nenhuma outra função do sistema faz cifra ou decifra.
3. A leitura passa pela pergunta de negócio `public.comex_ve_dado_bancario()`: administrador,
   diretor e coordenador. Comprador, financeiro e leitor não veem.
4. **Cada leitura grava** `audit_logs` com quem leu, quando, para qual fornecedor e por qual
   motivo. Ler é evento auditável, não consulta silenciosa.
5. O gatilho de auditoria **não copia a coluna `conta`**: o registro de alteração guarda que a
   conta mudou (e de quem era), nunca o valor. Sem isso a trilha viraria a maior cópia de dados
   bancários do banco.
6. `cifrar_conta` e `decifrar_conta` não têm `grant` para `anon`, `authenticated` nem
   `service_role`. Só a função do mesmo dono chama (ver `docs/operacao/cofre_de_segredos.md`).
7. Perdeu `DADOS_BANCARIOS_CHAVE`, perdeu as contas. O dono mantém cópia fora do sistema.

## O que nunca aparece

| Onde | Nunca |
| --- | --- |
| Log, atividade, alerta, mensagem de erro | a conta, nem cifrada, nem mascarada parcial |
| Token de link público | o valor: só o **hash** (HMAC com `LINK_PUBLICO_PEPPER`) |
| Tabela de integração | segredo de API; o segredo fica em secret do projeto ou no cofre |
| Resposta de API para a interface | a conta em claro, salvo o retorno de `fornecedor_dado_bancario_ler` para quem tem permissão |
| Semente, teste, migração, documento | qualquer valor de segredo; só o **nome** |
| Mensagem de exceção | o conteúdo da cifra ou a chave (`decifrar_conta` devolve mensagem fixa) |

## Anexo e arquivo pessoal (E205, E409)

- Documento de pessoa (RG, CPF, comprovante) fica no balde privado, com caminho que não
  contém nome nem documento, e link assinado de curta duração.
- O caminho do arquivo pode ser público ao time; o **conteúdo** não.
- LGPD: prazo de guarda e expurgo definidos em `comex_aplicar_retencao` (E205), com prova no
  `audit_logs` de que a remoção aconteceu.

## Como saber se esta regra está sendo respeitada

```sql
-- Nenhuma coluna de conta fora da tabela própria (quando a E075 existir).
select table_name, column_name
  from information_schema.columns
 where table_schema = 'public'
   and (column_name ~ '^(conta|agencia|iban|swift)$' or column_name ~ 'dado_banc')
   and table_name <> 'fornecedor_dado_bancario';

-- Nenhuma função pública executa a cifragem além das autorizadas.
select p.proname
  from pg_proc p join pg_namespace n on n.oid = p.pronamespace
 where n.nspname = 'public'
   and coalesce(p.prosrc, '') ~ 'public\.(cifrar_conta|decifrar_conta)\('
   and p.proname not in ('cifrar_conta', 'decifrar_conta', 'propor_dado_bancario',
                         'fornecedor_dado_bancario_ler');
```