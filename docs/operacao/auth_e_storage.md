# Auth e Storage (E030)

O que vale hoje no banco local, o que o dono precisa configurar no projeto da nuvem e a convencao
de caminho dos arquivos. Nenhuma chave nem senha vive neste arquivo.

## 1. O que esta no `supabase/config.toml`

Secao `[auth]`:

| Ajuste | Valor | Por que |
| --- | --- | --- |
| `site_url` | `http://localhost:8080` | Endereco do front local |
| `additional_redirect_urls` | `http://localhost:8080` e `/definir-senha` | O link do convite e da recuperacao cai em `/definir-senha` |
| `enable_signup` | `false` | Nao existe cadastro aberto: usuario entra por convite |
| `enable_anonymous_sign_ins` | `false` | Usuario anonimo recebe o papel `authenticated` do banco |
| `minimum_password_length` | `10` | Senha curta e recusada |

Secao `[auth.email]`: entrada por e-mail e senha ligada, `double_confirm_changes = true` (troca de
e-mail confirma nos dois enderecos). Segue `enable_confirmations = false` porque quem cria a conta e o
administrador, por convite (E291).

Modelos de e-mail em portugues, apontados em `[auth.email.template.invite]` e
`[auth.email.template.recovery]`:

- `supabase/templates/convite.html`
- `supabase/templates/recuperacao.html`

Os dois botoes levam a `/definir-senha` com `token_hash` e `type` (`invite` ou `recovery`). As telas
`/entrar`, `/recuperar-senha` e `/definir-senha` estao no contrato de telas.

No banco local os e-mails caem na caixa de teste do CLI (`[local_smtp]`, antigo `[inbucket]`), em
`http://localhost:54324`.

## 2. O que o dono configura no projeto da nuvem (E488 e E489)

Nada disto e aplicado por esta etapa: `config push` mexe em infraestrutura e fica para a publicacao.

1. **URL do site** com o valor de `APP_URL` (producao) e, no `additional_redirect_urls`, o mesmo valor
   terminado em `/definir-senha`.
2. **Desligar cadastro aberto** (*Allow new users to sign up* desligado) e entrada anonima.
3. **Senha minima de 10 caracteres**.
4. **Envio de e-mail pelo Resend**, como no molde do Supply. Host `smtp.resend.com`, porta `587`,
   usuario `resend`, senha na variavel `RESEND_API_KEY`, remetente em `ALERT_EMAIL_FROM`. A chave vive
   no cofre do projeto, nunca no `config.toml` nem no repositorio.
5. **Modelos de e-mail**: colar o conteudo de `supabase/templates/convite.html` e
   `supabase/templates/recuperacao.html`. Aviso do registro de mudancas da Supabase (03/06/2026): em
   projeto novo do plano gratuito, os modelos so podem ser personalizados com SMTP proprio, por isso o
   passo 4 vem antes.

## 3. Buckets do Storage

A migracao `20261231100400_storage_buckets.sql` cria cinco buckets, todos privados:

| Bucket | Limite | Tipos aceitos | Para que |
| --- | --- | --- | --- |
| `documentos` | 20 MB | sem restricao | Anexos do processo, incluindo XML da Aduana |
| `fotos` | 20 MB | JPEG, PNG, WEBP | Foto de produto e de inspecao |
| `importacoes` | 20 MB | CSV, XLSX | Planilhas que entram no sistema |
| `relatorios` | 20 MB | CSV, XLSX, PDF | Saida de relatorio |
| `publico` | 20 MB | sem restricao | Arquivo que chega por link publico |

`publico` tambem e privado: o que e publico passa por funcao de borda com token e URL assinada com
prazo, nunca por leitura direta. As policies de `storage.objects` sao da E204; ate la so o
`service_role` le e grava.

## 4. Convencao de caminho

Igual a `anexo.caminho`:

```
<tenant_id>/<entidade_tipo>/<entidade_id>/<uuid>-<nome>
```

- `tenant_id`: a empresa dona do arquivo (primeiro segmento, conferido por `ck_anexo_caminho_empresa`);
- `entidade_tipo`: nome da tabela em minusculas, com sublinhado (`processo_importacao`, `pedido_exterior`);
- `entidade_id`: identificador da linha;
- `<uuid>-<nome>`: identificador do objeto mais o nome original, para dois arquivos de mesmo nome nao
  se sobrescreverem.

## 5. Como conferir

```bash
npx supabase config validate
npx supabase db reset
npm run teste:banco
```

Consulta dos buckets:

```sql
select count(*), bool_or(public), min(file_size_limit), max(file_size_limit)
  from storage.buckets
 where id in ('documentos', 'fotos', 'importacoes', 'relatorios', 'publico');
-- esperado: 5 | f | 20971520 | 20971520
```